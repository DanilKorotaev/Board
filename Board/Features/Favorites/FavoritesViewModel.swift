import Observation

@MainActor
@Observable
final class FavoritesViewModel {
    private let auth: AuthService
    private let notesService: NotesService
    private let likes: LikesService

    init(auth: AuthService, notes: NotesService, likes: LikesService) {
        self.auth = auth
        self.notesService = notes
        self.likes = likes
    }

    var isSignedIn: Bool { auth.isSignedIn }

    var notes: [Note] {
        let ids = likes.likedNoteIDs(for: auth.session?.uid)
        return notesService.notes.filter { ids.contains($0.id) }
    }

    func isLiked(_ note: Note) -> Bool {
        likes.isLiked(note.id, by: auth.session?.uid)
    }

    func likeTapped(_ note: Note) {
        guard let uid = auth.session?.uid else { return }
        likes.toggle(noteID: note.id, userID: uid)
    }
}
