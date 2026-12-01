import FirebaseAuth
import Foundation
import Observation

@MainActor
@Observable
final class AuthService {
    private let firebase: FirebaseClient
    private let analytics: AnalyticsService
    private var listener: NSObjectProtocol?
    private(set) var session: Session?
    var isSignedIn: Bool { session != nil }

    init(firebase: FirebaseClient, analytics: AnalyticsService) {
        self.firebase = firebase
        self.analytics = analytics
        session = Self.session(from: Auth.auth().currentUser)
        listener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            let session = Self.session(from: user)
            Task { @MainActor in
                self?.session = session
            }
        }
    }

    func signIn(email: String, password: String) async throws {
        let email = try validatedEmail(email)
        guard password.count >= 6 else { throw AuthError.shortPassword }
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            session = Self.session(from: result.user)
            analytics.log(.login)
        } catch let error as AuthError {
            throw error
        } catch {
            throw AuthError(error)
        }
    }

    func signUp(email: String, password: String, confirmation: String) async throws {
        let email = try validatedEmail(email)
        guard password.count >= 6 else { throw AuthError.shortPassword }
        guard password == confirmation else { throw AuthError.passwordMismatch }
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            session = Self.session(from: result.user)
            analytics.log(.login)
        } catch let error as AuthError {
            throw error
        } catch {
            throw AuthError(error)
        }
    }

    func signOut() throws {
        try Auth.auth().signOut()
        session = nil
    }

    private nonisolated static func session(from user: User?) -> Session? {
        guard let user else { return nil }
        return Session(uid: user.uid, email: user.email ?? "")
    }

    private func validatedEmail(_ raw: String) throws -> String {
        let email = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !email.isEmpty else { throw AuthError.emptyEmail }
        let parts = email.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty, parts[1].contains(".") else {
            throw AuthError.invalidEmail
        }
        return email
    }
}

enum AuthError: LocalizedError {
    case emptyEmail
    case invalidEmail
    case shortPassword
    case passwordMismatch
    case invalidCredentials
    case emailTaken
    case network
    case providerDisabled
    case unknown

    var errorDescription: String? {
        switch self {
        case .emptyEmail:
            "Введите почту"
        case .invalidEmail:
            "Почта выглядит неправильно"
        case .shortPassword:
            "Пароль короче 6 символов"
        case .passwordMismatch:
            "Пароли не совпадают"
        case .invalidCredentials:
            "Неверная почта или пароль"
        case .emailTaken:
            "Эта почта уже зарегистрирована"
        case .network:
            "Нет связи с Firebase"
        case .providerDisabled:
            "В консоли не включён вход по почте"
        case .unknown:
            "Не удалось войти"
        }
    }
}

extension AuthError {
    init(_ error: Error) {
        let nsError = error as NSError
        guard nsError.domain == AuthErrors.domain, let code = AuthErrorCode(rawValue: nsError.code) else {
            self = .unknown
            return
        }
        switch code {
        case .invalidEmail:
            self = .invalidEmail
        case .wrongPassword, .userNotFound, .invalidCredential:
            self = .invalidCredentials
        case .emailAlreadyInUse:
            self = .emailTaken
        case .weakPassword:
            self = .shortPassword
        case .networkError:
            self = .network
        case .operationNotAllowed:
            self = .providerDisabled
        default:
            self = .unknown
        }
    }
}
