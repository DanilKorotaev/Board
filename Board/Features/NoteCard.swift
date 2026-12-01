import SwiftUI

struct NoteCard: View {
    let note: Note
    let isLiked: Bool
    let onLike: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(note.text)
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack {
                Text("\(note.authorEmail) · \(note.timeText)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 8)
                Button(action: onLike) {
                    HStack(spacing: 4) {
                        Image(systemName: isLiked ? "heart.fill" : "heart")
                        Text("\(note.likeCount)")
                            .font(.subheadline)
                    }
                    .foregroundStyle(isLiked ? Color.pink : Color.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isLiked ? "Убрать лайк, сейчас \(note.likeCount)" : "Лайк, \(note.likeCount)")
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}
