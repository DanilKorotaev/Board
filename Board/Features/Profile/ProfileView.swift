import SwiftUI

struct ProfileTab: View {
    let auth: AuthService

    @State private var model: ProfileViewModel
    @State private var path: [BoardRoute] = []

    init(auth: AuthService) {
        self.auth = auth
        _model = State(initialValue: ProfileViewModel(auth: auth))
    }

    var body: some View {
        NavigationStack(path: $path) {
            ProfileView(model: model, onSignIn: { path.append(.login) }, onSignUp: { path.append(.signUp) })
                .navigationDestination(for: BoardRoute.self) { route in
                    switch route {
                    case .login:
                        LoginView(auth: auth, onSuccess: { path = [] }, onSignUp: { path.append(.signUp) })
                            .toolbar(.hidden, for: .tabBar)
                    case .signUp:
                        SignUpView(auth: auth, onSuccess: { path = [] }, onSignIn: { path.removeLast() })
                            .toolbar(.hidden, for: .tabBar)
                    case .compose:
                        EmptyView()
                    }
                }
        }
    }
}

struct ProfileView: View {
    @Bindable var model: ProfileViewModel
    let onSignIn: () -> Void
    let onSignUp: () -> Void

    var body: some View {
        Group {
            if let email = model.email {
                GateView(
                    symbol: "person",
                    title: email,
                    message: "",
                    primary: "Выйти",
                    primaryAction: model.signOut
                )
            } else {
                GateView(
                    symbol: "person",
                    title: "Вы не вошли",
                    message: "Ленту можно читать без аккаунта.",
                    primary: "Войти",
                    secondary: "Создать аккаунт",
                    primaryAction: onSignIn,
                    secondaryAction: onSignUp
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Профиль")
    }
}
