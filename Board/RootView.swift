import SwiftUI

struct RootView: View {
    let auth: AuthService
    let notes: NotesService
    let likes: LikesService

    var body: some View {
        TabView {
            FeedTab(auth: auth, notes: notes, likes: likes)
                .tabItem { Label("Лента", systemImage: "list.bullet") }
            FavoritesTab(auth: auth, notes: notes, likes: likes)
                .tabItem { Label("Избранное", systemImage: "heart") }
            ProfileTab(auth: auth)
                .tabItem { Label("Профиль", systemImage: "person") }
        }
        .task(id: auth.session?.uid) {
            likes.watchCurrentUser()
        }
    }
}
