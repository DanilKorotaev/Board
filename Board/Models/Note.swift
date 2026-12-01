import Foundation

struct Note: Identifiable, Equatable {
    let id: String
    var text: String
    let authorId: String
    let authorEmail: String
    let createdAt: Date
    var likeCount: Int

    static let maxTextLength = 140
    static let adaLikedID = "n1"

    var timeText: String {
        Self.timeFormatter.string(from: createdAt)
    }

    static let samples: [Note] = [
        make(id: "n3", text: "Число лайков видно и без аккаунта", authorId: "ada", email: "ada@lecture.test", hour: 12, minute: 18, likeCount: 0),
        make(id: "n2", text: "Второй телефон пусть останется без входа", authorId: "ben", email: "ben@lecture.test", hour: 12, minute: 11, likeCount: 1),
        make(id: adaLikedID, text: "Берём Firestore, не свой сервер", authorId: "ada", email: "ada@lecture.test", hour: 12, minute: 4, likeCount: 4)
    ]

    private static func make(
        id: String,
        text: String,
        authorId: String,
        email: String,
        hour: Int,
        minute: Int,
        likeCount: Int
    ) -> Note {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let createdAt = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
        return Note(
            id: id,
            text: text,
            authorId: authorId,
            authorEmail: email,
            createdAt: createdAt,
            likeCount: likeCount
        )
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
}
