import Foundation
import SwiftUI
import UIKit
import UserNotifications

@MainActor
final class NotesStore: ObservableObject {
    @Published private(set) var notes: [MemoNote] = []
    @Published private(set) var labels: [MemoLabel] = []

    private let root: URL
    private var readOnlyAfterLoadFailure = false
    private let imageCache = NSCache<NSString, UIImage>()
    private var databaseURL: URL { root.appendingPathComponent("notes.json") }
    private var photosDirectory: URL { root.appendingPathComponent("Photos", isDirectory: true) }

    init() {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        root = support.appendingPathComponent("GhiChuMau", isDirectory: true)
        try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: photosDirectory, withIntermediateDirectories: true)
        imageCache.countLimit = 80
        load()
    }

    func find(_ id: UUID) -> MemoNote? {
        notes.first { $0.id == id }
    }

    @discardableResult
    func create(kind: NoteKind, labelID: UUID? = nil, reminderAt: Date? = nil) -> MemoNote {
        var note = MemoNote()
        note.kind = kind
        note.labelID = labelID
        note.reminderAt = reminderAt
        if kind == .checklist { note.items = [ChecklistItem()] }
        // Keep an empty note as an in-memory draft until it has real content.
        return note
    }

    func upsert(_ draft: MemoNote) {
        var note = draft
        // Remove transient empty checklist placeholders before comparing the note.
        // Merely opening/closing the editor must not update the edit timestamp.
        note.items.removeAll { $0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        let now = Date()
        let shouldUpdateReminder: Bool
        var removedPhotos: [String] = []

        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            let saved = notes[index]
            // The store owns both dates. A stale editor snapshot cannot overwrite them.
            note.createdAt = saved.createdAt
            note.modifiedAt = saved.modifiedAt
            var comparableSaved = saved
            comparableSaved.items.removeAll { $0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            guard note != comparableSaved else { return }

            shouldUpdateReminder =
                saved.reminderAt != note.reminderAt ||
                saved.title != note.title ||
                saved.body != note.body ||
                saved.kind != note.kind ||
                saved.isLocked != note.isLocked ||
                saved.isArchived != note.isArchived ||
                saved.deletedAt != note.deletedAt

            removedPhotos = saved.photoNames.filter { !note.photoNames.contains($0) }
            note.modifiedAt = now
            notes[index] = note
        } else {
            // Never create an empty note just by opening and leaving its editor.
            guard note.hasMeaningfulContent else { return }
            note.createdAt = now
            note.modifiedAt = now
            shouldUpdateReminder = note.reminderAt != nil
            notes.append(note)
        }

        persist()
        cleanupUnusedPhotos(removedPhotos)
        if shouldUpdateReminder {
            scheduleReminder(for: note)
        }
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
        cleanupUnusedPhotos(note.photoNames)
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [note.id.uuidString])
        persist()
    }

    // Batch operations write only changed notes and never alter their creation dates.
    private func updateMany(_ ids: Set<UUID>, change: (inout MemoNote) -> Void) {
        guard !ids.isEmpty else { return }
        let now = Date()
        var didChange = false
        for index in notes.indices where ids.contains(notes[index].id) {
            var updated = notes[index]
            change(&updated)
            guard updated != notes[index] else { continue }
            updated.modifiedAt = now
            notes[index] = updated
            didChange = true
            scheduleReminder(for: updated)
        }
        if didChange { persist() }
    }

    func pinMany(_ ids: Set<UUID>, pinned: Bool) {
        updateMany(ids) { $0.isPinned = pinned }
    }

    func lockMany(_ ids: Set<UUID>, locked: Bool) {
        updateMany(ids) { $0.isLocked = locked }
    }

    func archiveMany(_ ids: Set<UUID>, archived: Bool) {
        updateMany(ids) { $0.isArchived = archived }
    }

    func labelMany(_ ids: Set<UUID>, labelID: UUID?) {
        updateMany(ids) { $0.labelID = labelID }
    }

    func trashMany(_ ids: Set<UUID>) {
        updateMany(ids) {
            $0.deletedAt = Date()
            $0.reminderAt = nil
        }
    }

    func restoreMany(_ ids: Set<UUID>) {
        updateMany(ids) { $0.deletedAt = nil }
    }

    func deleteForeverMany(_ ids: Set<UUID>) {
        guard !ids.isEmpty else { return }
        let removed = notes.filter { ids.contains($0.id) }
        notes.removeAll { ids.contains($0.id) }
        cleanupUnusedPhotos(Array(Set(removed.flatMap(\.photoNames))))
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: removed.map { $0.id.uuidString }
        )
        persist()
    }

    func addLabel(_ name: String, color: NoteColor = .yellow) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, !labels.contains(where: { $0.name.localizedCaseInsensitiveCompare(clean) == .orderedSame }) else { return }
        labels.append(MemoLabel(name: clean, color: color))
        persist()
    }

    func updateLabelColor(_ label: MemoLabel, color: NoteColor) {
        guard let index = labels.firstIndex(where: { $0.id == label.id }) else { return }
        guard labels[index].color != color else { return }
        labels[index].color = color
        persist()
    }

    func deleteLabel(_ label: MemoLabel) {
        guard labels.contains(where: { $0.id == label.id }) else { return }
        labels.removeAll { $0.id == label.id }
        let now = Date()
        for index in notes.indices where notes[index].labelID == label.id {
            notes[index].labelID = nil
            notes[index].modifiedAt = now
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
            imageCache.setObject(image, forKey: filename as NSString)
            return filename
        } catch {
            return nil
        }
    }

    func image(for filename: String) -> UIImage? {
        let key = filename as NSString
        if let cached = imageCache.object(forKey: key) {
            return cached
        }
        guard let data = try? Data(contentsOf: photoURL(for: filename)),
              let decoded = UIImage(data: data) else { return nil }
        imageCache.setObject(decoded, forKey: key)
        return decoded
    }

    func cleanupUnusedPhotos(_ candidates: [String]) {
        guard !candidates.isEmpty else { return }
        let referenced = Set(notes.flatMap(\.photoNames))
        for name in Set(candidates) where !referenced.contains(name) {
            imageCache.removeObject(forKey: name as NSString)
            try? FileManager.default.removeItem(at: photoURL(for: name))
        }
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
        // Use ISO-safe date format so Vietnamese locales never introduce "/" into the file path.
        let filename = "GhiChuMau-backup-" + NoteDateText.backupFileDate(Date()) + ".json"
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
        imageCache.removeAllObjects()
        for (name, imageData) in backup.photos {
            guard (name as NSString).lastPathComponent == name, name.hasSuffix(".jpg") else { continue }
            try imageData.write(to: photoURL(for: name), options: .atomic)
        }
        notes = backup.database.notes
        labels = backup.database.labels
        readOnlyAfterLoadFailure = false
        persist()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        for note in notes { scheduleReminder(for: note) }
    }

    private func load() {
        if !FileManager.default.fileExists(atPath: databaseURL.path) {
            labels = [
                MemoLabel(name: "Cá nhân", color: .yellow),
                MemoLabel(name: "Công việc", color: .blue),
                MemoLabel(name: "Mua sắm", color: .green)
            ]
            persist()
            return
        }
        do {
            let data = try Data(contentsOf: databaseURL)
            let database = try JSONDecoder().decode(NotesDatabase.self, from: data)
            notes = database.notes
            labels = database.labels
        } catch {
            readOnlyAfterLoadFailure = true
            print("Unable to read existing notes; original file preserved: \(error)")
        }
    }

    private func persist() {
        guard !readOnlyAfterLoadFailure else {
            print("Database is read-only due to an earlier load failure; original file not overwritten.")
            return
        }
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
            // Never reveal the content of a locked note on the iPhone lock screen.
            content.title = note.isLocked ? "Nhắc ghi chú đã khóa" : (note.title.isEmpty ? "Nhắc ghi chú" : note.title)
            content.body = note.isLocked ? "Mở Ghi Chú Màu để xem nội dung." :
                (note.kind == .text ? String(note.body.prefix(130)) : "Bạn có danh sách cần hoàn thành.")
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
