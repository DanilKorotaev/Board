import Observation

@MainActor
@Observable
final class AuthViewModel {
    enum Mode {
        case signIn
        case signUp
    }

    private let auth: AuthService
    let mode: Mode

    var email = ""
    var password = ""
    var confirmation = ""
    var errorMessage: String?

    init(auth: AuthService, mode: Mode) {
        self.auth = auth
        self.mode = mode
    }

    func clearError() {
        errorMessage = nil
    }

    func submit() -> Bool {
        do {
            switch mode {
            case .signIn:
                try auth.signIn(email: email, password: password)
            case .signUp:
                try auth.signUp(email: email, password: password, confirmation: confirmation)
            }
            errorMessage = nil
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
