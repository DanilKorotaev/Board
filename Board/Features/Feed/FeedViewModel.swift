import Observation

@MainActor
@Observable
final class FeedViewModel {
    private let auth: AuthService
    private let notesService: NotesService
    private let likes: LikesService

    init(auth: AuthService, notes: NotesService, likes: LikesService) {
        self.auth = auth
        self.notesService = notes
        self.likes = likes
    }

    var notes: [Note] { notesService.notes }
    var loadError: String? { notesService.loadError }

    func isLiked(_ note: Note) -> Bool {
        likes.isLiked(note.id, by: auth.session?.uid)
    }

    func plusRoute() -> BoardRoute {
        auth.isSignedIn ? .compose : .login
    }

    func likeTapped(_ note: Note) -> BoardRoute? {
        guard let uid = auth.session?.uid else { return .login }
        likes.toggle(noteID: note.id, userID: uid)
        return nil
    }
}
