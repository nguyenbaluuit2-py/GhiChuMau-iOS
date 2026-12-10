import SwiftUI

// Unified card for notes and checklists. Their content differs, not their
// spacing, typography, colors or metadata hierarchy.
struct NoteCardView: View {
    let note: MemoNote
    var compact: Bool = false
    var showPin: Bool = true
    var labelName: String? = nil
    var selecting: Bool = false

    @AppStorage("uiTextScale") private var uiTextScale = 1.0
    @AppStorage("noteTextSize") private var noteTextSize = 17.0
    @AppStorage("noteFontChoice") private var noteFontChoice = NoteFontChoice.system.rawValue

    private var typeface: NoteFontChoice { NoteFontChoice(rawValue: noteFontChoice) ?? .system }
    private var scale: CGFloat { CGFloat(uiTextScale) }
    private var typeSymbol: String { note.kind == .checklist ? "checklist" : "note.text" }
    private var typeName: String { note.kind == .checklist ? "Việc cần làm" : "Ghi chú" }
    private var titleText: String {
        if note.isLocked { return "Ghi chú đã khóa" }
        return note.title.isEmpty ? typeName : note.title
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .center, spacing: 6) {
                    Image(systemName: note.isLocked ? "lock.fill" : typeSymbol)
                        .font(.system(size: 12, weight: .semibold))
                    Text(note.isLocked ? "Riêng tư" : (labelName ?? typeName))
                        .font(.system(size: 12 * min(scale, 1.2), weight: .medium))
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    if selecting {
                        Color.clear.frame(width: 32, height: 24)
                    }
                    if note.isPinned && showPin {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .rotationEffect(.degrees(30))
                            .accessibilityLabel("Đã ghim")
                    }
                }
                .foregroundStyle(.black.opacity(0.58))

                Text(titleText)
                    .font(typeface.font(size: max(compact ? 18 : 16,
                                                   CGFloat(noteTextSize) * 0.82) * scale,
                                        bold: true))
                    .foregroundStyle(.black.opacity(0.86))
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if note.isLocked {
                    Text("Cần Face ID hoặc mật mã để xem")
                        .font(.system(size: 13 * scale))
                        .foregroundStyle(.black.opacity(0.62))
                        .lineLimit(2)
                } else {
                    if !note.preview.isEmpty {
                        Text(note.preview)
                            .font(typeface.font(size: min(CGFloat(noteTextSize) * 0.76, 21) * scale))
                            .foregroundStyle(.black.opacity(0.72))
                            .lineLimit(compact ? 2 : 4)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    if note.kind == .checklist {
                        let filled = note.items.filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
                        if !filled.isEmpty {
                            Label("\(filled.filter(\.isDone).count)/\(filled.count) hoàn thành", systemImage: "checkmark.circle")
                                .font(.system(size: 12 * min(scale, 1.2), weight: .medium))
                                .foregroundStyle(.black.opacity(0.60))
                        }
                    }
                    if !note.photoNames.isEmpty {
                        Label("\(note.photoNames.count) ảnh", systemImage: "photo")
                            .font(.system(size: 12 * min(scale, 1.2)))
                            .foregroundStyle(.black.opacity(0.60))
                    }
                }

                Spacer(minLength: 3)
            }
            .padding(12)
            .frame(minHeight: compact ? 70 : 104, alignment: .topLeading)

            VStack(alignment: .leading, spacing: 4) {
                Label("Tạo: \(NoteDateText.dateTime(note.createdAt))", systemImage: "calendar.badge.plus")
                Label("Sửa: \(NoteDateText.dateTime(note.modifiedAt))", systemImage: "clock.arrow.circlepath")
                if note.reminderAt != nil {
                    Label("Có nhắc nhở", systemImage: "alarm")
                }
            }
            .font(GCMDesign.supporting(scale))
            .monospacedDigit()
            .foregroundStyle(.black.opacity(0.55))
            .lineLimit(2)
            .minimumScaleFactor(0.87)
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(note.color.background)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            ZStack {
                note.color.background
                Color.white.opacity(0.48)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: GCMDesign.cardRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: GCMDesign.cardRadius, style: .continuous)
                .strokeBorder(note.color.background, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}
