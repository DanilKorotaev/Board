import Foundation
import Observation

@MainActor
@Observable
final class NotesService {
    private let firebase: FirebaseClient
    private(set) var notes: [Note] = Note.samples

    init(firebase: FirebaseClient) {
        self.firebase = firebase
    }

    func add(text: String, author: Session) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= Note.maxTextLength else { return }
        let note = Note(
            id: UUID().uuidString,
            text: trimmed,
            authorId: author.uid,
            authorEmail: author.email,
            createdAt: Date(),
            likeCount: 0
        )
        notes.insert(note, at: 0)
    }

    func changeLikeCount(noteID: String, delta: Int) {
        guard let index = notes.firstIndex(where: { $0.id == noteID }) else { return }
        var note = notes[index]
        note.likeCount = max(0, note.likeCount + delta)
        notes[index] = note
    }
}
