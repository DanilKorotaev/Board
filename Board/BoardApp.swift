import SwiftUI

@main
struct BoardApp: App {
    @State private var auth: AuthService
    @State private var notes: NotesService
    @State private var likes: LikesService

    init() {
        let firebase = FirebaseClient()
        let auth = AuthService(firebase: firebase)
        let notes = NotesService(firebase: firebase)
        let likes = LikesService(firebase: firebase, notes: notes, auth: auth)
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
