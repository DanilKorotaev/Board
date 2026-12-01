import SwiftUI

struct FeedTab: View {
    let auth: AuthService
    let notes: NotesService
    let likes: LikesService

    @State private var model: FeedViewModel
    @State private var path: [BoardRoute] = []

    init(auth: AuthService, notes: NotesService, likes: LikesService) {
        self.auth = auth
        self.notes = notes
        self.likes = likes
        _model = State(initialValue: FeedViewModel(auth: auth, notes: notes, likes: likes))
    }

    var body: some View {
        NavigationStack(path: $path) {
            FeedView(model: model) { route in
                path.append(route)
            }
            .navigationDestination(for: BoardRoute.self) { route in
                destination(route)
            }
        }
    }

    @ViewBuilder
    private func destination(_ route: BoardRoute) -> some View {
        switch route {
        case .compose:
            ComposeView(auth: auth, notes: notes) { path = [] }
                .toolbar(.hidden, for: .tabBar)
        case .login:
            LoginView(auth: auth, onSuccess: { path = [] }, onSignUp: { path.append(.signUp) })
                .toolbar(.hidden, for: .tabBar)
        case .signUp:
            SignUpView(auth: auth, onSuccess: { path = [] }, onSignIn: { path.removeLast() })
                .toolbar(.hidden, for: .tabBar)
        }
    }
}

struct FeedView: View {
    @Bindable var model: FeedViewModel
    let open: (BoardRoute) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                if let loadError = model.loadError {
                    Text(loadError)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if model.notes.isEmpty && model.loadError == nil {
                    Text("Пока пусто. Первая записка создаст коллекцию notes.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                }
                ForEach(model.notes) { note in
                    NoteCard(note: note, isLiked: model.isLiked(note)) {
                        if let route = model.likeTapped(note) {
                            open(route)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Доска")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    open(model.plusRoute())
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Новая записка")
            }
        }
    }
}
