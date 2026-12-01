import Observation

@MainActor
@Observable
final class ComposeViewModel {
    private let auth: AuthService
    private let notes: NotesService

    var text = "" {
        didSet {
            if text.count > Note.maxTextLength {
                text = String(text.prefix(Note.maxTextLength))
            }
        }
    }

    init(auth: AuthService, notes: NotesService) {
        self.auth = auth
        self.notes = notes
    }

    var errorMessage: String?
    var countText: String { "\(text.count) / \(Note.maxTextLength)" }

    var canPublish: Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && auth.isSignedIn
    }

    func publish() async -> Bool {
        guard let session = auth.session, canPublish else { return false }
        do {
            try await notes.add(text: text, author: session)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "Сервер отклонил запись. Откройте правила Firestore."
            return false
        }
    }
}
