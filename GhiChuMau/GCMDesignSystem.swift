import SwiftUI

// Ghi Chu Mau v1.6: unified iOS-native visual language for home, cards,
// calendar, editor controls, settings and lightweight non-dimming popups.
// No third-party dependencies. Note data and storage remain compatible.
enum GCMDesign {
    static let accent = Color.orange
    static let ink = Color.primary
    static let secondaryInk = Color.secondary
    static let canvas = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    static let subduedSurface = Color(uiColor: .tertiarySystemGroupedBackground)
    static let hairline = Color.primary.opacity(0.08)

    static let cardRadius: CGFloat = 15
    static let panelRadius: CGFloat = 16
    static let fieldRadius: CGFloat = 12
    static let buttonRadius: CGFloat = 15
    static let touchSize: CGFloat = 44
    static let pageInset: CGFloat = 16
    static let itemGap: CGFloat = 12

    // Keep persisted picker tags compatible with earlier versions.
    static func textScale(_ stored: Double) -> CGFloat {
        switch stored {
        case 0.90: return 1.0
        case 1.15: return 1.35
        case 1.30: return 1.55
        default: return 1.15
        }
    }

    static func title(_ factor: CGFloat = 1) -> Font {
        .system(size: 25 * factor, weight: .bold, design: .rounded)
    }

    static func sectionTitle(_ factor: CGFloat = 1) -> Font {
        .system(size: 19 * factor, weight: .bold, design: .rounded)
    }

    static func control(_ factor: CGFloat = 1) -> Font {
        .system(size: 15 * factor, weight: .semibold)
    }

    static func supporting(_ factor: CGFloat = 1) -> Font {
        .system(size: 13.5 * factor, weight: .regular)
    }
}

// Icon button with at least 44x44 touch area.
struct GCMIconAction: View {
    let symbol: String
    let label: String
    var destructive = false
    var active = false
    var size: CGFloat = 19
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size, weight: .medium))
                .foregroundStyle(destructive ? Color.red : GCMDesign.accent)
                .frame(width: GCMDesign.touchSize, height: GCMDesign.touchSize)
                .background(active ? GCMDesign.accent.opacity(0.12) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

struct GCMFilterChip: View {
    let text: String
    let selected: Bool
    var fill: Color = GCMDesign.surface
    var pastel = false
    var scale: CGFloat = 1
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 14 * min(scale, 1.35), weight: selected ? .semibold : .medium))
                .lineLimit(1)
                .foregroundStyle(selected ? Color.white : (pastel ? Color.black.opacity(0.84) : Color.primary))
                .padding(.horizontal, 14)
                .frame(minHeight: 38)
                .background(selected ? GCMDesign.accent : fill, in: Capsule())
                .overlay {
                    Capsule().strokeBorder(
                        selected ? Color.clear : (pastel ? Color.black.opacity(0.08) : GCMDesign.hairline),
                        lineWidth: 0.75
                    )
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct GCMEmptyMessage: View {
    let symbol: String
    let title: String
    let detail: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 29, weight: .regular))
                .foregroundStyle(GCMDesign.accent.opacity(0.82))
                .frame(width: 64, height: 64)
                .background(GCMDesign.accent.opacity(0.10), in: Circle())
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
            Text(detail)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.vertical, 32)
        .accessibilityElement(children: .combine)
    }
}

struct GCMSelectionAction: View {
    let symbol: String
    let title: String
    var destructive = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(.system(size: 10.5, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(isEnabled ? (destructive ? Color.red : GCMDesign.accent) : Color.secondary.opacity(0.5))
            .frame(maxWidth: .infinity)
            .frame(minHeight: 46)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel(title)
    }
}

struct GCMPopupRow: View {
    let title: String
    let symbol: String
    var destructive = false
    var selected = false
    var swatch: Color? = nil
    var showDivider = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 11) {
                if let swatch {
                    Circle()
                        .fill(swatch)
                        .frame(width: 16, height: 16)
                        .overlay(Circle().strokeBorder(Color.black.opacity(0.14), lineWidth: 0.75))
                        .frame(width: 22)
                } else {
                    Image(systemName: symbol)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(destructive ? Color.red : (selected ? GCMDesign.accent : Color.primary.opacity(0.82)))
                        .frame(width: 22)
                }
                Text(title)
                    .font(.system(size: 15, weight: selected ? .semibold : .medium))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(destructive ? Color.red : (selected ? GCMDesign.accent : Color.primary))
                Spacer(minLength: 4)
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(GCMDesign.accent)
                }
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 46)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) {
            if showDivider {
                GCMDesign.hairline.frame(height: 0.5).padding(.leading, 47)
            }
        }
    }
}

// Symbol-only label shared by Menu, PhotosPicker and action buttons in editor.
// This is deliberately not a Button so that it can sit inside native controls.
struct GCMToolbarSymbol: View {
    let symbol: String
    var tint: Color = GCMDesign.accent

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 19, weight: .medium))
            .foregroundStyle(tint)
            .frame(width: GCMDesign.touchSize, height: GCMDesign.touchSize)
            .contentShape(Rectangle())
    }
}

// Shared sheet for creating a label with both name and pastel color.
struct GCMNewLabelSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var color: NoteColor = .yellow
    let onSave: (String, NoteColor) -> Void

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Tên nhãn") {
                    TextField("Ví dụ: Học tập, Ý tưởng...", text: $name)
                        .textInputAutocapitalization(.sentences)
                }
                Section("Màu nhãn") {
                    HStack(spacing: 10) {
                        ForEach(NoteColor.allCases) { option in
                            Button {
                                color = option
                            } label: {
                                Circle()
                                    .fill(option.background)
                                    .frame(width: 34, height: 34)
                                    .overlay(Circle().strokeBorder(Color.black.opacity(0.14), lineWidth: 1))
                                    .overlay {
                                        if color == option {
                                            Image(systemName: "checkmark")
                                                .font(.caption.bold())
                                                .foregroundStyle(.black)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Màu \(option.title)")
                            .accessibilityAddTraits(color == option ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Thêm nhãn mới")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Thêm") {
                        onSave(trimmedName, color)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(trimmedName.isEmpty)
                }
            }
        }
        .presentationDetents([.height(290)])
        .presentationDragIndicator(.visible)
        .tint(GCMDesign.accent)
    }
}
