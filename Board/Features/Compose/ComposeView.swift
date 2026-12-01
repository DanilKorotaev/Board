import SwiftUI

struct ComposeView: View {
    @State private var model: ComposeViewModel
    let onPublished: () -> Void

    init(auth: AuthService, notes: NotesService, onPublished: @escaping () -> Void) {
        _model = State(initialValue: ComposeViewModel(auth: auth, notes: notes))
        self.onPublished = onPublished
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("О чём записка?", text: $model.text, axis: .vertical)
                .lineLimit(6...12)
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
            Text(model.countText)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
            if let errorMessage = model.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
            Button("Опубликовать") {
                Task {
                    if await model.publish() {
                        onPublished()
                    }
                }
            }
            .buttonStyle(BoardPrimaryButtonStyle())
            .disabled(!model.canPublish)
            .padding(.top, 8)
            Spacer()
        }
        .padding(16)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Новая записка")
        .navigationBarTitleDisplayMode(.inline)
    }
}
