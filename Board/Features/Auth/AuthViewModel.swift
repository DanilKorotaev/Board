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
    var isSubmitting = false

    init(auth: AuthService, mode: Mode) {
        self.auth = auth
        self.mode = mode
    }

    func clearError() {
        errorMessage = nil
    }

    func submit() async -> Bool {
        guard !isSubmitting else { return false }
        isSubmitting = true
        defer { isSubmitting = false }
        do {
            switch mode {
            case .signIn:
                try await auth.signIn(email: email, password: password)
            case .signUp:
                try await auth.signUp(email: email, password: password, confirmation: confirmation)
            }
            errorMessage = nil
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
