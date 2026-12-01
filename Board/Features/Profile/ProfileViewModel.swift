import Observation

@MainActor
@Observable
final class ProfileViewModel {
    private let auth: AuthService

    init(auth: AuthService) {
        self.auth = auth
    }

    var email: String? { auth.session?.email }

    func signOut() {
        try? auth.signOut()
    }
}
