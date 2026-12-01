import SwiftUI

struct AuthForm: View {
    @Bindable var model: AuthViewModel
    let title: String
    let submitTitle: String
    let alternateTitle: String
    let onSubmit: () -> Void
    let onAlternate: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                field("Почта", text: $model.email, secure: false)
                field("Пароль", text: $model.password, secure: true)
                if model.mode == .signUp {
                    field("Пароль ещё раз", text: $model.confirmation, secure: true)
                }
                if let errorMessage = model.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
                Button(submitTitle, action: onSubmit)
                    .buttonStyle(BoardPrimaryButtonStyle())
                    .disabled(model.isSubmitting)
                    .padding(.top, 8)
                Button(alternateTitle, action: onAlternate)
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: model.email) { _, _ in model.clearError() }
        .onChange(of: model.password) { _, _ in model.clearError() }
        .onChange(of: model.confirmation) { _, _ in model.clearError() }
    }

    private func field(_ title: String, text: Binding<String>, secure: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
            Group {
                if secure {
                    SecureField("", text: text)
                } else {
                    TextField("ada@lecture.test", text: text)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                }
            }
            .textContentType(secure ? .password : .emailAddress)
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

struct BoardPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Color.blue, in: RoundedRectangle(cornerRadius: 12))
    }
}
