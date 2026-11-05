import SwiftUI

struct NoteCardView: View {
    let note: MemoNote
    var compact: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 5) {
                Text(note.title.isEmpty ? (note.kind == .checklist ? "Danh sách" : "Ghi chú") : note.title)
                    .font(.system(size: compact ? 17 : 16, weight: .bold))
                    .foregroundStyle(.black.opacity(0.84))
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.black.opacity(0.57))
                        .rotationEffect(.degrees(30))
                }
            }
            if !note.preview.isEmpty {
                Text(note.preview)
                    .font(.system(size: 14))
                    .foregroundStyle(.black.opacity(0.7))
                    .lineLimit(compact ? 5 : 7)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if !note.photoNames.isEmpty {
                Label("\(note.photoNames.count) ảnh", systemImage: "photo")
                    .font(.caption)
                    .foregroundStyle(.black.opacity(0.6))
            }
            Spacer(minLength: 0)
            HStack(spacing: 3) {
                if note.kind == .checklist {
                    Image(systemName: "checklist")
                }
                if note.reminderAt != nil {
                    Image(systemName: "alarm")
                }
                Spacer(minLength: 0)
                Text(note.modifiedAt, format: .dateTime.day().month())
            }
            .font(.caption2)
            .foregroundStyle(.black.opacity(0.5))
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: compact ? 105 : 155)
        .background(note.color.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.black.opacity(0.045)))
        .shadow(color: .black.opacity(0.045), radius: 3, y: 2)
    }
}
