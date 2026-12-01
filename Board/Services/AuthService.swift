import Foundation
import Observation

@MainActor
@Observable
final class AuthService {
    private let firebase: FirebaseClient
    private(set) var session: Session?
    var isSignedIn: Bool { session != nil }

    init(firebase: FirebaseClient) {
        self.firebase = firebase
    }

    private var accounts: [String: Account] = [
        Seed.email: Account(uid: Seed.uid, password: Seed.password)
    ]

    func signIn(email: String, password: String) throws {
        let email = try validatedEmail(email)
        guard password.count >= 6 else { throw AuthError.shortPassword }
        guard let account = accounts[email], account.password == password else {
            throw AuthError.invalidCredentials
        }
        session = Session(uid: account.uid, email: email)
    }

    func signUp(email: String, password: String, confirmation: String) throws {
        let email = try validatedEmail(email)
        guard password.count >= 6 else { throw AuthError.shortPassword }
        guard password == confirmation else { throw AuthError.passwordMismatch }
        guard accounts[email] == nil else { throw AuthError.emailTaken }
        let account = Account(uid: UUID().uuidString, password: password)
        accounts[email] = account
        session = Session(uid: account.uid, email: email)
    }

    func signOut() {
        session = nil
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

struct Account {
    let uid: String
    let password: String
}

enum Seed {
    static let email = "ada@lecture.test"
    static let password = "lecture"
    static let uid = "ada"
}

enum AuthError: LocalizedError {
    case emptyEmail
    case invalidEmail
    case shortPassword
    case passwordMismatch
    case invalidCredentials
    case emailTaken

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
        }
    }
}
