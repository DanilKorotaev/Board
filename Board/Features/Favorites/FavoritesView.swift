import SwiftUI

struct FavoritesTab: View {
    let auth: AuthService
    let notes: NotesService
    let likes: LikesService

    @State private var model: FavoritesViewModel
    @State private var path: [BoardRoute] = []

    init(auth: AuthService, notes: NotesService, likes: LikesService) {
        self.auth = auth
        self.notes = notes
        self.likes = likes
        _model = State(initialValue: FavoritesViewModel(auth: auth, notes: notes, likes: likes))
    }

    var body: some View {
        NavigationStack(path: $path) {
            FavoritesView(model: model) {
                path.append(.login)
            }
            .navigationDestination(for: BoardRoute.self) { route in
                switch route {
                case .login:
                    LoginView(auth: auth, onSuccess: { path = [] }, onSignUp: { path.append(.signUp) })
                        .toolbar(.hidden, for: .tabBar)
                case .signUp:
                    SignUpView(auth: auth, onSuccess: { path = [] }, onSignIn: { path.removeLast() })
                        .toolbar(.hidden, for: .tabBar)
                case .compose:
                    EmptyView()
                }
            }
        }
    }
}

struct FavoritesView: View {
    @Bindable var model: FavoritesViewModel
    let onSignIn: () -> Void

    var body: some View {
        Group {
            if !model.isSignedIn {
                GateView(
                    symbol: "heart",
                    title: "Избранное",
                    message: "Здесь будут записки, которые вы лайкнули.",
                    primary: "Войти",
                    primaryAction: onSignIn
                )
            } else if model.notes.isEmpty {
                GateView(
                    symbol: "heart",
                    title: "Пока нет лайков",
                    message: "Лайкните записку в ленте.",
                    primary: nil,
                    primaryAction: nil
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(model.notes) { note in
                            NoteCard(note: note, isLiked: model.isLiked(note)) {
                                model.likeTapped(note)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Избранное")
    }
}

struct GateView: View {
    let symbol: String
    let title: String
    let message: String
    let primary: String?
    let secondary: String?
    let primaryAction: (() -> Void)?
    let secondaryAction: (() -> Void)?

    init(
        symbol: String,
        title: String,
        message: String,
        primary: String?,
        secondary: String? = nil,
        primaryAction: (() -> Void)?,
        secondaryAction: (() -> Void)? = nil
    ) {
        self.symbol = symbol
        self.title = title
        self.message = message
        self.primary = primary
        self.secondary = secondary
        self.primaryAction = primaryAction
        self.secondaryAction = secondaryAction
    }

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 28))
                .foregroundStyle(.blue)
                .frame(width: 88, height: 88)
                .background(Color(.secondarySystemGroupedBackground), in: Circle())
            Text(title)
                .font(.title2.weight(.bold))
                .padding(.top, 8)
            if !message.isEmpty {
                Text(message)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            if let primary, let primaryAction {
                Button(primary, action: primaryAction)
                    .buttonStyle(BoardPrimaryButtonStyle())
                    .padding(.top, 16)
            }
            if let secondary, let secondaryAction {
                Button(secondary, action: secondaryAction)
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
        }
        .padding(.horizontal, 28)
    }
}
