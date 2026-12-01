import FirebaseFirestore
import Foundation
import Observation

@MainActor
@Observable
final class LikesService {
    private let firebase: FirebaseClient
    private let notes: NotesService
    private let auth: AuthService
    private let analytics: AnalyticsService
    private let collection: CollectionReference
    private var listener: ListenerRegistration?
    private var watchedUID: String?
    private(set) var likedNoteIDs: Set<String> = []

    init(firebase: FirebaseClient, notes: NotesService, auth: AuthService, analytics: AnalyticsService) {
        self.firebase = firebase
        self.notes = notes
        self.auth = auth
        self.analytics = analytics
        collection = Firestore.firestore().collection("likes")
    }

    func watchCurrentUser() {
        let uid = auth.session?.uid
        guard uid != watchedUID else { return }
        listener?.remove()
        listener = nil
        watchedUID = uid
        likedNoteIDs = []
        guard let uid else { return }
        listener = collection
            .whereField("userId", isEqualTo: uid)
            .addSnapshotListener { [weak self] snapshot, _ in
                let ids = Set(snapshot?.documents.compactMap { $0.data()["noteId"] as? String } ?? [])
                Task { @MainActor in
                    self?.likedNoteIDs = ids
                }
            }
    }

    func isLiked(_ noteID: String, by uid: String?) -> Bool {
        guard uid != nil else { return false }
        return likedNoteIDs.contains(noteID)
    }

    func likedNoteIDs(for uid: String?) -> Set<String> {
        guard uid != nil else { return [] }
        return likedNoteIDs
    }

    func toggle(noteID: String, userID: String) {
        let likeRef = collection.document("\(noteID)_\(userID)")
        let noteRef = notes.document(noteID)
        let database = Firestore.firestore()
        Task {
            do {
                let result = try await database.runTransaction { transaction, errorPointer in
                    do {
                        let like = try transaction.getDocument(likeRef)
                        let note = try transaction.getDocument(noteRef)
                        let current = Self.intValue(note.data()?["likeCount"])
                        let adding = !like.exists
                        if adding {
                            transaction.setData(["noteId": noteID, "userId": userID], forDocument: likeRef)
                            transaction.updateData(["likeCount": current + 1], forDocument: noteRef)
                        } else {
                            transaction.deleteDocument(likeRef)
                            transaction.updateData(["likeCount": current - 1], forDocument: noteRef)
                        }
                        return NSNumber(value: adding)
                    } catch let error as NSError {
                        errorPointer?.pointee = error
                        return NSNumber(value: false)
                    }
                }
                if (result as? NSNumber)?.boolValue == true {
                    analytics.log(.noteLiked)
                }
            } catch {}
        }
    }

    private nonisolated static func intValue(_ value: Any?) -> Int {
        if let value = value as? Int { return value }
        if let value = value as? Int64 { return Int(value) }
        if let value = value as? NSNumber { return value.intValue }
        return 0
    }
}
