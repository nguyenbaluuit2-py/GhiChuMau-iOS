import Foundation
import SwiftUI
import UIKit
import UserNotifications

@MainActor
final class NotesStore: ObservableObject {
    @Published private(set) var notes: [MemoNote] = []
    @Published private(set) var labels: [MemoLabel] = []

    private let root: URL
    private var databaseURL: URL { root.appendingPathComponent("notes.json") }
    private var photosDirectory: URL { root.appendingPathComponent("Photos", isDirectory: true) }

    init() {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        root = support.appendingPathComponent("GhiChuMau", isDirectory: true)
        try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: photosDirectory, withIntermediateDirectories: true)
        load()
    }

    func find(_ id: UUID) -> MemoNote? {
        notes.first { $0.id == id }
    }

    @discardableResult
    func create(kind: NoteKind, labelID: UUID? = nil) -> MemoNote {
        var note = MemoNote()
        note.kind = kind
        note.labelID = labelID
        if kind == .checklist { note.items = [ChecklistItem()] }
        // Keep an empty note as an in-memory draft until it has real content.
        // Otherwise tapping + and closing the editor leaves empty cards on the home screen.
        return note
    }

    func upsert(_ draft: MemoNote) {
        var note = draft
        // Do not save blank checklist placeholders into the database.
        note.items.removeAll { $0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        note.modifiedAt = Date()
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
        } else {
            notes.append(note)
        }
        persist()
        scheduleReminder(for: note)
    }

    func setPinned(_ note: MemoNote, to newValue: Bool) {
        var updated = note
        updated.isPinned = newValue
        upsert(updated)
    }

    func archive(_ note: MemoNote) {
        var updated = note
        updated.isArchived.toggle()
        upsert(updated)
    }

    func moveToTrash(_ note: MemoNote) {
        var updated = note
        updated.deletedAt = Date()
        updated.reminderAt = nil
        upsert(updated)
    }

    func restore(_ note: MemoNote) {
        var updated = note
        updated.deletedAt = nil
        upsert(updated)
    }

    func deleteForever(_ note: MemoNote) {
        notes.removeAll { $0.id == note.id }
        for name in note.photoNames where !notes.contains(where: { $0.photoNames.contains(name) }) {
            try? FileManager.default.removeItem(at: photoURL(for: name))
        }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [note.id.uuidString])
        persist()
    }

    func addLabel(_ name: String, color: NoteColor = .yellow) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, !labels.contains(where: { $0.name.localizedCaseInsensitiveCompare(clean) == .orderedSame }) else { return }
        labels.append(MemoLabel(name: clean, color: color))
        persist()
    }

    func deleteLabel(_ label: MemoLabel) {
        labels.removeAll { $0.id == label.id }
        for index in notes.indices where notes[index].labelID == label.id {
            notes[index].labelID = nil
        }
        persist()
    }

    func photoURL(for filename: String) -> URL {
        photosDirectory.appendingPathComponent((filename as NSString).lastPathComponent)
    }

    func addPhoto(_ data: Data) -> String? {
        guard let image = UIImage(data: data),
              let jpeg = image.jpegData(compressionQuality: 0.82) else { return nil }
        let filename = UUID().uuidString + ".jpg"
        do {
            try jpeg.write(to: photoURL(for: filename), options: [.atomic, .completeFileProtectionUnlessOpen])
            return filename
        } catch {
            return nil
        }
    }

    func image(for filename: String) -> UIImage? {
        guard let data = try? Data(contentsOf: photoURL(for: filename)) else { return nil }
        return UIImage(data: data)
    }

    func exportBackup() throws -> URL {
        var photos: [String: Data] = [:]
        for name in Set(notes.flatMap(\.photoNames)) {
            if let data = try? Data(contentsOf: photoURL(for: name)) {
                photos[name] = data
            }
        }
        let backup = NotesBackup(database: NotesDatabase(notes: notes, labels: labels), photos: photos)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(backup)
        let filename = "GhiChuMau-backup-" + Date().formatted(.dateTime.year().month().day()) + ".json"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try data.write(to: url, options: .atomic)
        return url
    }

    func importBackup(from url: URL) throws {
        let didStart = url.startAccessingSecurityScopedResource()
        defer { if didStart { url.stopAccessingSecurityScopedResource() } }
        let data = try Data(contentsOf: url)
        let backup = try JSONDecoder().decode(NotesBackup.self, from: data)
        guard backup.version == 1 else { throw BackupError.unsupportedVersion }
        for (name, imageData) in backup.photos {
            guard (name as NSString).lastPathComponent == name, name.hasSuffix(".jpg") else { continue }
            try imageData.write(to: photoURL(for: name), options: .atomic)
        }
        notes = backup.database.notes
        labels = backup.database.labels
        persist()
        for note in notes { scheduleReminder(for: note) }
    }

    private func load() {
        guard let data = try? Data(contentsOf: databaseURL),
              let database = try? JSONDecoder().decode(NotesDatabase.self, from: data) else {
            labels = [
                MemoLabel(name: "Cá nhân", color: .yellow),
                MemoLabel(name: "Công việc", color: .blue),
                MemoLabel(name: "Mua sắm", color: .green)
            ]
            persist()
            return
        }
        notes = database.notes
        labels = database.labels
    }

    private func persist() {
        do {
            let data = try JSONEncoder().encode(NotesDatabase(notes: notes, labels: labels))
            try data.write(to: databaseURL, options: [.atomic, .completeFileProtectionUnlessOpen])
        } catch {
            print("Unable to save notes: \(error)")
        }
    }

    private func scheduleReminder(for note: MemoNote) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [note.id.uuidString])
        guard let date = note.reminderAt, date > Date(), note.deletedAt == nil, !note.isArchived else { return }
        center.requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = note.title.isEmpty ? "Nhắc ghi chú" : note.title
            content.body = note.kind == .text ? String(note.body.prefix(130)) : "Bạn có danh sách cần hoàn thành."
            content.sound = .default
            let fields = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: fields, repeats: false)
            let request = UNNotificationRequest(identifier: note.id.uuidString, content: content, trigger: trigger)
            center.add(request)
        }
    }

    enum BackupError: LocalizedError {
        case unsupportedVersion
        var errorDescription: String? { "Định dạng sao lưu chưa được hỗ trợ." }
    }
}
