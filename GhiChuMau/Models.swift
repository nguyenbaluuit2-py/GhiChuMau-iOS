import Foundation
import SwiftUI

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
    var isArchived: Bool = false
    var deletedAt: Date? = nil
    var createdAt: Date = Date()
    var modifiedAt: Date = Date()
    var reminderAt: Date? = nil
    var items: [ChecklistItem] = []
    var photoNames: [String] = []

    // A new note is only kept when the user actually enters content or adds an attachment/reminder.
    // Color and label alone are not considered content.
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

struct NotesBackup: Codable {
    var version: Int = 1
    var exportedAt: Date = Date()
    var database: NotesDatabase
    var photos: [String: Data]
}
