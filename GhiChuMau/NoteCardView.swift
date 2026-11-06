import SwiftUI

struct NoteCardView: View {
    let note: MemoNote
    var compact: Bool = false
    var showPin: Bool = true

    @AppStorage("uiTextScale") private var uiTextScale = 1.0
    @AppStorage("noteTextSize") private var noteTextSize = 17.0
    @AppStorage("noteFontChoice") private var noteFontChoice = NoteFontChoice.system.rawValue

    private var typeface: NoteFontChoice { NoteFontChoice(rawValue: noteFontChoice) ?? .system }
    private var sizeScale: CGFloat { CGFloat(uiTextScale) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 7) {
                if note.isLocked {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(.black.opacity(0.62))
                }
                Text(note.isLocked ? "Ghi chú đã khóa" :
                     (note.title.isEmpty ? (note.kind == .checklist ? "Danh sách" : "Ghi chú") : note.title))
                    .font(typeface.font(size: (compact ? 18 : 16) * sizeScale, bold: true))
                    .foregroundStyle(.black.opacity(0.84))
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if note.isPinned && showPin {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 12 * sizeScale))
                        .foregroundStyle(.black.opacity(0.55))
                        .rotationEffect(.degrees(30))
                }
            }

            if note.isLocked {
                Text("Yêu cầu Face ID hoặc mật mã để xem")
                    .font(.system(size: 13 * sizeScale))
                    .foregroundStyle(.black.opacity(0.6))
                    .lineLimit(2)
            } else {
                if !note.preview.isEmpty {
                    Text(note.preview)
                        .font(typeface.font(size: CGFloat(noteTextSize) * 0.83 * sizeScale))
                        .foregroundStyle(.black.opacity(0.72))
                        .lineLimit(compact ? 5 : 6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if !note.photoNames.isEmpty {
                    Label("\(note.photoNames.count) ảnh", systemImage: "photo")
                        .font(.system(size: 12 * sizeScale))
                        .foregroundStyle(.black.opacity(0.60))
                }
            }
            Spacer(minLength: 0)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 4) {
                    if note.kind == .checklist { Image(systemName: "checklist") }
                    if note.reminderAt != nil { Image(systemName: "alarm") }
                    Image(systemName: "calendar.badge.plus")
                    Text("Tạo: \(NoteDateText.dateTime(note.createdAt))")
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                }
                HStack(spacing: 4) {
                    Image(systemName: "clock.arrow.circlepath")
                    Text("Sửa: \(NoteDateText.dateTime(note.modifiedAt))")
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                }
            }
            // Keep timestamps readable even at the largest global UI text size.
            .font(.system(size: 11.5 * min(sizeScale, 1.12)))
            .foregroundStyle(.black.opacity(0.54))
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: compact ? 114 : 160)
        .background(note.color.background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(.black.opacity(0.055)))
        .shadow(color: .black.opacity(0.045), radius: 3, y: 2)
    }
}
