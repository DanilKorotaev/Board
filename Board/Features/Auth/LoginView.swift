import SwiftUI

struct LoginView: View {
    @State private var model: AuthViewModel
    let onSuccess: () -> Void
    let onSignUp: () -> Void

    init(auth: AuthService, onSuccess: @escaping () -> Void, onSignUp: @escaping () -> Void) {
        _model = State(initialValue: AuthViewModel(auth: auth, mode: .signIn))
        self.onSuccess = onSuccess
        self.onSignUp = onSignUp
    }

    var body: some View {
        AuthForm(
            model: model,
            title: "Вход",
            submitTitle: "Войти",
            alternateTitle: "Создать аккаунт",
            onSubmit: {
                Task {
                    if await model.submit() { onSuccess() }
                }
            },
            onAlternate: onSignUp
        )
    }
}
