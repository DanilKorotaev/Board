import FirebaseFirestore
import Foundation
import Observation

@MainActor
@Observable
final class NotesService {
    private let firebase: FirebaseClient
    private let collection: CollectionReference
    private var listener: ListenerRegistration?
    private(set) var notes: [Note] = []
    private(set) var loadError: String?

    init(firebase: FirebaseClient) {
        self.firebase = firebase
        collection = Firestore.firestore().collection("notes")
        listen()
    }

    func add(text: String, author: Session) async throws {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= Note.maxTextLength else { return }
        try await collection.addDocument(data: [
            "text": trimmed,
            "authorId": author.uid,
            "authorEmail": author.email,
            "createdAt": FieldValue.serverTimestamp(),
            "likeCount": 0
        ])
    }

    func document(_ id: String) -> DocumentReference {
        collection.document(id)
    }

    func changeLikeCount(noteID: String, delta: Int) {
        guard let index = notes.firstIndex(where: { $0.id == noteID }) else { return }
        var note = notes[index]
        note.likeCount = max(0, note.likeCount + delta)
        notes[index] = note
    }

    private func listen() {
        listener = collection
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                let notes = snapshot?.documents.compactMap(Self.note(from:)) ?? []
                let message = (error != nil && snapshot == nil) ? "Лента не открылась. Смотрим правила Firestore." : nil
                Task { @MainActor in
                    self?.notes = notes
                    self?.loadError = message
                }
            }
    }

    private nonisolated static func note(from document: QueryDocumentSnapshot) -> Note? {
        let data = document.data()
        guard
            let text = data["text"] as? String,
            let authorId = data["authorId"] as? String,
            let authorEmail = data["authorEmail"] as? String,
            let createdAt = (data["createdAt"] as? Timestamp)?.dateValue()
        else { return nil }
        return Note(
            id: document.documentID,
            text: text,
            authorId: authorId,
            authorEmail: authorEmail,
            createdAt: createdAt,
            likeCount: Self.intValue(data["likeCount"])
        )
    }

    private nonisolated static func intValue(_ value: Any?) -> Int {
        if let value = value as? Int { return value }
        if let value = value as? Int64 { return Int(value) }
        if let value = value as? NSNumber { return value.intValue }
        return 0
    }
}
