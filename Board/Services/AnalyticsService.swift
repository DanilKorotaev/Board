import FirebaseAnalytics
import Foundation

enum BoardEvent: String {
    case open = "board_open"
    case login = "login"
    case noteAdded = "note_added"
    case noteLiked = "note_liked"
}

final class AnalyticsService {
    private let firebase: FirebaseClient

    init(firebase: FirebaseClient) {
        self.firebase = firebase
    }

    func log(_ event: BoardEvent) {
        Analytics.logEvent(event.rawValue, parameters: nil)
    }
}
