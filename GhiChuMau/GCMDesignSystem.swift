import SwiftUI

// Ghi Chu Mau v1.5: a single visual language for home, cards, calendar,
// editor controls, settings and anchored action menus.
// No third-party dependencies. Note data and storage remain unchanged.
enum GCMDesign {
    static let accent = Color.orange
    static let ink = Color.primary
    static let secondaryInk = Color.secondary
    static let canvas = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    static let subduedSurface = Color(uiColor: .tertiarySystemGroupedBackground)
    static let hairline = Color.primary.opacity(0.08)

    static let cardRadius: CGFloat = 14
    static let panelRadius: CGFloat = 18
    static let fieldRadius: CGFloat = 12
    static let buttonRadius: CGFloat = 15
    static let touchSize: CGFloat = 44
    static let pageInset: CGFloat = 16
    static let itemGap: CGFloat = 12

    // Keep persisted picker tags compatible with earlier versions.
    static func textScale(_ stored: Double) -> CGFloat {
        switch stored {
        case 0.90: return 0.90
        case 1.15: return 1.30
        case 1.30: return 1.50
        default: return 1.0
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
        .system(size: 12.5 * factor, weight: .regular)
    }
}

// Only icon appearance changes. Every control keeps its original button action
// and screen position. The button hit area is always at least 44x44 points.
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
                .background(active ? GCMDesign.accent.opacity(0.10) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

struct GCMActionCapsule: View {
    let title: String
    let symbol: String
    var filled: Bool = true
    var scale: CGFloat = 1
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(GCMDesign.control(scale))
                .lineLimit(1)
                .minimumScaleFactor(0.74)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .foregroundStyle(filled ? Color.white : GCMDesign.accent)
                .background(filled ? GCMDesign.accent : GCMDesign.surface,
                            in: Capsule())
                .overlay {
                    Capsule().strokeBorder(filled ? Color.clear : GCMDesign.accent.opacity(0.40))
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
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
                .font(.system(size: 14 * scale, weight: selected ? .semibold : .medium))
                .lineLimit(1)
                .foregroundStyle(selected ? Color.white : (pastel ? Color.black : Color.primary))
                .padding(.horizontal, 14)
                .frame(minHeight: GCMDesign.touchSize)
                .background(selected ? GCMDesign.accent : fill, in: Capsule())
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
                .foregroundStyle(GCMDesign.accent.opacity(0.78))
                .frame(width: 64, height: 64)
                .background(GCMDesign.accent.opacity(0.08), in: Circle())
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
    let label: String
    var destructive = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(isEnabled ? (destructive ? Color.red : GCMDesign.accent) : Color.gray)
                .frame(maxWidth: .infinity)
                .frame(minHeight: GCMDesign.touchSize)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel(label)
    }
}

struct GCMPopupRow: View {
    let title: String
    let symbol: String
    var destructive = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 17, weight: .medium))
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .lineLimit(2)
                Spacer(minLength: 0)
            }
            .foregroundStyle(destructive ? Color.red : Color.primary)
            .padding(.horizontal, 16)
            .frame(minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) {
            GCMDesign.hairline.frame(height: 0.5).padding(.leading, 52)
        }
    }
}

// Symbol-only label shared by Menu, PhotosPicker and action buttons in editor.
// This is deliberately not a Button so that it can sit inside native controls.
struct GCMToolbarSymbol: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 20, weight: .medium))
            .foregroundStyle(GCMDesign.accent)
            .frame(width: GCMDesign.touchSize, height: GCMDesign.touchSize)
            .contentShape(Rectangle())
    }
}
