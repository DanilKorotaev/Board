import Foundation
import Observation

@MainActor
@Observable
final class LikesService {
    private let firebase: FirebaseClient
    private let notes: NotesService
    private var likedByUser: [String: Set<String>] = [
        Seed.uid: [Note.adaLikedID]
    ]

    init(firebase: FirebaseClient, notes: NotesService) {
        self.firebase = firebase
        self.notes = notes
    }

    func isLiked(_ noteID: String, by uid: String?) -> Bool {
        guard let uid else { return false }
        return likedByUser[uid]?.contains(noteID) ?? false
    }

    func likedNoteIDs(for uid: String?) -> Set<String> {
        guard let uid else { return [] }
        return likedByUser[uid] ?? []
    }

    func toggle(noteID: String, userID: String) {
        var liked = likedByUser[userID] ?? []
        let adding = !liked.contains(noteID)
        if adding {
            liked.insert(noteID)
        } else {
            liked.remove(noteID)
        }
        likedByUser[userID] = liked
        notes.changeLikeCount(noteID: noteID, delta: adding ? 1 : -1)
    }
}
