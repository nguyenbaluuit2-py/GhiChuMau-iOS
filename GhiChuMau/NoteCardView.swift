import SwiftUI

// Unified pastel card for notes and checklists.
// True pastel background (no white wash), integrated selection indicator
// so nothing floats on top of card text, and compact metadata badges.
struct NoteCardView: View {
    let note: MemoNote
    var compact: Bool = false
    var showPin: Bool = true
    var labelName: String? = nil
    var selecting: Bool = false
    var isSelected: Bool = false

    @AppStorage("uiTextScale") private var uiTextScale = 1.0
    @AppStorage("noteTextSize") private var noteTextSize = 17.0
    @AppStorage("noteFontChoice") private var noteFontChoice = NoteFontChoice.system.rawValue

    private var typeface: NoteFontChoice { NoteFontChoice(rawValue: noteFontChoice) ?? .system }
    private var scale: CGFloat { GCMDesign.textScale(uiTextScale) }
    private var cardScale: CGFloat { min(scale, 1.32) }
    private var typeSymbol: String { note.kind == .checklist ? "checklist" : "note.text" }
    private var typeName: String { note.kind == .checklist ? "Việc cần làm" : "Ghi chú" }
    private var titleText: String {
        if note.isLocked { return "Ghi chú đã khóa" }
        return note.title.isEmpty ? typeName : note.title
    }

    private var filledChecklistItems: [ChecklistItem] {
        note.items.filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    private var shortReminderText: String? {
        guard let date = note.reminderAt else { return nil }
        return NoteDateText.shortReminder(date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            // Header row: label/type on left, pin or inline selection check on right.
            HStack(alignment: .center, spacing: 6) {
                Image(systemName: note.isLocked ? "lock.fill" : typeSymbol)
                    .font(.system(size: 11.5, weight: .semibold))
                Text(note.isLocked ? "Riêng tư" : (labelName ?? typeName))
                    .font(.system(size: 11.5 * cardScale, weight: .semibold))
                    .lineLimit(1)
                Spacer(minLength: 4)
                if selecting {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(isSelected ? GCMDesign.accent : Color.black.opacity(0.32))
                } else if note.isPinned && showPin {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 11.5, weight: .semibold))
                        .rotationEffect(.degrees(30))
                        .foregroundStyle(Color.black.opacity(0.55))
                        .accessibilityLabel("Đã ghim")
                }
            }
            .foregroundStyle(Color.black.opacity(0.56))

            // Title
            Text(titleText)
                .font(typeface.font(
                    size: min(max(16.5, CGFloat(noteTextSize) * 0.92), 23) * cardScale,
                    bold: true
                ))
                .foregroundStyle(Color.black.opacity(0.88))
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Body preview or locked hint
            if note.isLocked {
                Text("Cần Face ID hoặc mật mã để xem")
                    .font(.system(size: 13 * cardScale))
                    .foregroundStyle(Color.black.opacity(0.60))
                    .lineLimit(2)
            } else if !note.preview.isEmpty {
                Text(note.preview)
                    .font(typeface.font(
                        size: max(14, min(CGFloat(noteTextSize) * 0.84, 21)) * cardScale
                    ))
                    .foregroundStyle(Color.black.opacity(0.72))
                    .lineLimit(compact ? 2 : 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer(minLength: 2)

            // Footer metadata badges (checklist progress, photos, reminder)
            if !note.isLocked && hasFooterBadges {
                HStack(spacing: 8) {
                    if note.kind == .checklist && !filledChecklistItems.isEmpty {
                        let done = filledChecklistItems.filter(\.isDone).count
                        badge(symbol: "checkmark.circle", text: "\(done)/\(filledChecklistItems.count)")
                    }
                    if !note.photoNames.isEmpty {
                        badge(symbol: "photo", text: "\(note.photoNames.count)")
                    }
                    if let reminderText = shortReminderText {
                        badge(symbol: "alarm", text: reminderText)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.top, 2)
            } else if note.isLocked, let reminderText = shortReminderText {
                HStack(spacing: 6) {
                    badge(symbol: "alarm", text: reminderText)
                    Spacer(minLength: 0)
                }
                .padding(.top, 2)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: compact ? 76 : 112, alignment: .topLeading)
        .background(note.color.background)
        .clipShape(RoundedRectangle(cornerRadius: GCMDesign.cardRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: GCMDesign.cardRadius, style: .continuous)
                .strokeBorder(
                    selecting && isSelected ? GCMDesign.accent : Color.black.opacity(0.08),
                    lineWidth: selecting && isSelected ? 2.5 : 0.85
                )
        }
        .shadow(color: Color.black.opacity(selecting && isSelected ? 0.10 : 0.045),
                radius: selecting && isSelected ? 6 : 3, y: 2)
        .opacity(selecting && !isSelected ? 0.86 : 1.0)
        .accessibilityElement(children: .combine)
    }

    private var hasFooterBadges: Bool {
        (note.kind == .checklist && !filledChecklistItems.isEmpty) ||
        !note.photoNames.isEmpty ||
        note.reminderAt != nil
    }

    private func badge(symbol: String, text: String) -> some View {
        HStack(spacing: 3.5) {
            Image(systemName: symbol)
                .font(.system(size: 10.5, weight: .semibold))
            Text(text)
                .font(.system(size: 11 * min(cardScale, 1.2), weight: .medium))
                .lineLimit(1)
        }
        .foregroundStyle(Color.black.opacity(0.64))
        .padding(.horizontal, 7)
        .padding(.vertical, 3.5)
        .background(Color.black.opacity(0.065), in: Capsule())
    }
}
