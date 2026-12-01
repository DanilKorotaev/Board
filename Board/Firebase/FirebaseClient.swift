import FirebaseCore

final class FirebaseClient {
    init() {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
    }
}
