import SwiftUI

@main
struct BoardApp: App {
    @State private var auth: AuthService
    @State private var notes: NotesService
    @State private var likes: LikesService

    init() {
        let firebase = FirebaseClient()
        let analytics = AnalyticsService(firebase: firebase)
        let auth = AuthService(firebase: firebase, analytics: analytics)
        let notes = NotesService(firebase: firebase, analytics: analytics)
        let likes = LikesService(firebase: firebase, notes: notes, auth: auth, analytics: analytics)
        analytics.log(.open)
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
