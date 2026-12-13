import Foundation
import SwiftUI
import LocalAuthentication

enum NoteKind: String, Codable, CaseIterable {
    case text
    case checklist
}

enum NoteColor: String, Codable, CaseIterable, Identifiable {
    case yellow, peach, green, blue, lilac, pink, white
    var id: String { rawValue }

    var title: String {
        switch self {
        case .yellow: return "Vàng"
        case .peach: return "Cam"
        case .green: return "Xanh lá"
        case .blue: return "Xanh dương"
        case .lilac: return "Tím"
        case .pink: return "Hồng"
        case .white: return "Trắng"
        }
    }

    var background: Color {
        switch self {
        case .yellow: return Color(red: 1.00, green: 0.97, blue: 0.68)
        case .peach: return Color(red: 1.00, green: 0.84, blue: 0.70)
        case .green: return Color(red: 0.80, green: 0.94, blue: 0.75)
        case .blue: return Color(red: 0.76, green: 0.90, blue: 0.99)
        case .lilac: return Color(red: 0.88, green: 0.83, blue: 0.99)
        case .pink: return Color(red: 1.00, green: 0.84, blue: 0.90)
        case .white: return Color(red: 0.98, green: 0.98, blue: 0.97)
        }
    }
}

// All fonts below are system fonts provided by iOS; no external font is bundled.
enum NoteFontChoice: String, CaseIterable, Identifiable {
    case system, rounded, serif, avenir, monospaced
    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "Mặc định (iPhone)"
        case .rounded: return "Bo tròn"
        case .serif: return "Có chân"
        case .avenir: return "Avenir Next"
        case .monospaced: return "Đơn cách"
        }
    }

    func font(size: CGFloat, bold: Bool = false) -> Font {
        let weight: Font.Weight = bold ? .bold : .regular
        switch self {
        case .system: return .system(size: size, weight: weight)
        case .rounded: return .system(size: size, weight: weight, design: .rounded)
        case .serif: return .system(size: size, weight: weight, design: .serif)
        case .avenir: return .custom(bold ? "AvenirNext-DemiBold" : "AvenirNext-Regular", size: size)
        case .monospaced: return .system(size: size, weight: weight, design: .monospaced)
        }
    }
}

enum NoteDateText {
    // Shared read-only formatters avoid allocating DateFormatters per note card.
    private static let dateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.dateFormat = "dd/MM/yyyy HH:mm"
        return formatter
    }()

    private static let timeOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    private static let shortDayTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.dateFormat = "dd/MM HH:mm"
        return formatter
    }()

    private static let monthYearFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.dateFormat = "'Tháng' M, yyyy"
        return formatter
    }()

    private static let fullDayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.dateFormat = "EEEE, dd/MM"
        return formatter
    }()

    private static let backupFileFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    static func dateTime(_ date: Date) -> String {
        dateTimeFormatter.string(from: date)
    }

    static func shortReminder(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date) {
            return "Hôm nay " + timeOnlyFormatter.string(from: date)
        }
        if Calendar.current.isDateInTomorrow(date) {
            return "Ngày mai " + timeOnlyFormatter.string(from: date)
        }
        return shortDayTimeFormatter.string(from: date)
    }

    static func monthYear(_ date: Date) -> String {
        monthYearFormatter.string(from: date)
    }

    static func fullDay(_ date: Date) -> String {
        let raw = fullDayFormatter.string(from: date)
        return raw.prefix(1).uppercased() + raw.dropFirst()
    }

    static func backupFileDate(_ date: Date) -> String {
        backupFileFormatter.string(from: date)
    }
}

enum NoteSearch {
    static func normalize(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "vi_VN"))
            .replacingOccurrences(of: "đ", with: "d")
            .replacingOccurrences(of: "Đ", with: "d")
            .lowercased()
    }

    static func matches(_ source: String, query: String) -> Bool {
        let needle = normalize(query.trimmingCharacters(in: .whitespacesAndNewlines))
        return needle.isEmpty || normalize(source).contains(needle)
    }
}

// A device owner authentication prompt. This is a UI access lock, not per-note encryption.
enum NoteAccess {
    static func authenticate(reason: String, completion: @escaping (Bool) -> Void) {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            completion(false)
            return
        }
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { success, _ in
            DispatchQueue.main.async { completion(success) }
        }
    }
}

struct ChecklistItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var text: String = ""
    var isDone: Bool = false
}

struct MemoNote: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String = ""
    var body: String = ""
    var kind: NoteKind = .text
    var color: NoteColor = .yellow
    var labelID: UUID? = nil
    var isPinned: Bool = false
    var isLocked: Bool = false
    var isArchived: Bool = false
    var deletedAt: Date? = nil
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var reminderAt: Date? = nil
    var items: [ChecklistItem] = []
    var photoNames: [String] = []

    // Explicit decoding ensures v1.0-v1.2 notes without isLocked continue to load.
    init() {}

    private enum CodingKeys: String, CodingKey {
        case id, title, body, kind, color, labelID, isPinned, isLocked, isArchived
        case deletedAt, createdAt, modifiedAt, reminderAt, items, photoNames
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        title = try values.decodeIfPresent(String.self, forKey: .title) ?? ""
        body = try values.decodeIfPresent(String.self, forKey: .body) ?? ""
        kind = try values.decodeIfPresent(NoteKind.self, forKey: .kind) ?? .text
        color = try values.decodeIfPresent(NoteColor.self, forKey: .color) ?? .yellow
        labelID = try values.decodeIfPresent(UUID.self, forKey: .labelID)
        isPinned = try values.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        isLocked = try values.decodeIfPresent(Bool.self, forKey: .isLocked) ?? false
        isArchived = try values.decodeIfPresent(Bool.self, forKey: .isArchived) ?? false
        deletedAt = try values.decodeIfPresent(Date.self, forKey: .deletedAt)
        createdAt = try values.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        modifiedAt = try values.decodeIfPresent(Date.self, forKey: .modifiedAt) ?? createdAt
        reminderAt = try values.decodeIfPresent(Date.self, forKey: .reminderAt)
        items = try values.decodeIfPresent([ChecklistItem].self, forKey: .items) ?? []
        photoNames = try values.decodeIfPresent([String].self, forKey: .photoNames) ?? []
    }

    var hasMeaningfulContent: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        items.contains { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } ||
        !photoNames.isEmpty || reminderAt != nil
    }

    var searchText: String {
        ([title, body] + items.map(\.text)).joined(separator: " ")
    }

    var preview: String {
        if kind == .text { return body }
        return items.filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .prefix(5).map { ($0.isDone ? "✓ " : "□ ") + $0.text }
            .joined(separator: "\n")
    }
}

struct MemoLabel: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var color: NoteColor = .yellow
}

struct NotesDatabase: Codable {
    var notes: [MemoNote]
    var labels: [MemoLabel]
}

// Keep backup version 1: adding an optional/defaulted note field is backwards compatible.
struct NotesBackup: Codable {
    var version: Int = 1
    var exportedAt: Date = Date()
    var database: NotesDatabase
    var photos: [String: Data]
}
