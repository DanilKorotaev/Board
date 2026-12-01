import SwiftUI

@main
struct BoardApp: App {
    @State private var auth: AuthService
    @State private var notes: NotesService
    @State private var likes: LikesService

    init() {
        let auth = AuthService()
        let notes = NotesService()
        let likes = LikesService(notes: notes)
        _auth = State(initialValue: auth)
        _notes = State(initialValue: notes)
        _likes = State(initialValue: likes)
    }

    var body: some Scene {
        WindowGroup {
            RootView(auth: auth, notes: notes, likes: likes)
        }
    }
}
