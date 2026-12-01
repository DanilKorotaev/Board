import SwiftUI

struct SignUpView: View {
    @State private var model: AuthViewModel
    let onSuccess: () -> Void
    let onSignIn: () -> Void

    init(auth: AuthService, onSuccess: @escaping () -> Void, onSignIn: @escaping () -> Void) {
        _model = State(initialValue: AuthViewModel(auth: auth, mode: .signUp))
        self.onSuccess = onSuccess
        self.onSignIn = onSignIn
    }

    var body: some View {
        AuthForm(
            model: model,
            title: "Новый аккаунт",
            submitTitle: "Создать аккаунт",
            alternateTitle: "Войти",
            onSubmit: {
                Task {
                    if await model.submit() { onSuccess() }
                }
            },
            onAlternate: onSignIn
        )
    }
}
