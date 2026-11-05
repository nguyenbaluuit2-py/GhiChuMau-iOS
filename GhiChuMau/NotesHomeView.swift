import SwiftUI
import UIKit

enum NoteScope: Hashable {
    case all, pinned, archived, trash, label(UUID)
}

struct NotesHomeView: View {
    @EnvironmentObject private var store: NotesStore
    @State private var scope: NoteScope = .all
    @State private var query = ""
    @State private var openedNote: MemoNote?
    @AppStorage("notesGridMode") private var gridMode = true
    @AppStorage("notesSortOrder") private var sortOrder = "modified"
    @AppStorage("uiTextScale") private var uiTextScale = 1.0
    @State private var showNewLabel = false
    @State private var newLabelName = ""
    @State private var selecting = false
    @State private var selectedIDs: Set<UUID> = []
    @State private var showBatchTrashConfirmation = false
    @State private var showBatchEraseConfirmation = false
    @State private var showAuthError = false

    private var factor: CGFloat { CGFloat(uiTextScale) }

    private var visible: [MemoNote] {
        store.notes.filter { note in
            let inScope: Bool
            switch scope {
            case .all: inScope = note.deletedAt == nil && !note.isArchived
            case .pinned: inScope = note.deletedAt == nil && !note.isArchived && note.isPinned
            case .archived: inScope = note.deletedAt == nil && note.isArchived
            case .trash: inScope = note.deletedAt != nil
            case .label(let id): inScope = note.deletedAt == nil && !note.isArchived && note.labelID == id
            }
            guard inScope else { return false }
            // Locked content is not indexed or shown until the note is authenticated.
            return query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                (!note.isLocked && NoteSearch.matches(note.searchText, query: query))
        }
        .sorted { first, second in
            if first.isPinned != second.isPinned && scope != .trash { return first.isPinned }
            switch sortOrder {
            case "created": return first.createdAt > second.createdAt
            case "title": return first.title.localizedStandardCompare(second.title) == .orderedAscending
            default: return first.modifiedAt > second.modifiedAt
            }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                topBar
                searchField
                labelTabs
                listOptions

                if visible.isEmpty {
                    ContentUnavailableView(
                        query.isEmpty ? "Chưa có ghi chú" : "Không tìm thấy ghi chú",
                        systemImage: query.isEmpty ? "note.text.badge.plus" : "magnifyingglass",
                        description: Text(query.isEmpty ? "Bấm Ghi chú mới hoặc Việc cần làm để bắt đầu." :
                                            "Có thể tìm tiếng Việt không dấu. Nội dung ghi chú đã khóa được ẩn.")
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(
                            columns: gridMode ? [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)] : [GridItem(.flexible())],
                            spacing: 12
                        ) {
                            ForEach(visible) { note in
                                noteTile(note)
                            }
                        }
                        .padding(14)
                    }
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .safeAreaInset(edge: .bottom) {
                if selecting {
                    // Keep the v1.3 combined actions at the bottom, while v1.4
                    // icon shortcuts remain visible above the note list.
                    bulkActionBar
                } else if scope != .trash {
                    createButtons
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $openedNote) { note in
                NoteEditorView(note: note, isNew: store.find(note.id) == nil)
                    .environmentObject(store)
            }
            .alert("Thêm nhãn mới", isPresented: $showNewLabel) {
                TextField("Tên nhãn", text: $newLabelName)
                Button("Hủy", role: .cancel) { newLabelName = "" }
                Button("Thêm") { store.addLabel(newLabelName); newLabelName = "" }
            } message: {
                Text("Nhãn sẽ xuất hiện thành thẻ để phân loại ghi chú.")
            }
            .alert("Không thể xác thực", isPresented: $showAuthError) {
                Button("Đóng", role: .cancel) { }
            } message: {
                Text("Hãy mở khóa iPhone bằng Face ID hoặc mật mã và thử lại.")
            }
            .confirmationDialog("Chuyển ghi chú đã chọn vào thùng rác?", isPresented: $showBatchTrashConfirmation) {
                Button("Chuyển \(selectedIDs.count) ghi chú vào thùng rác", role: .destructive) {
                    withAccessForSelected {
                        store.trashMany(selectedIDs)
                        endSelection()
                    }
                }
                Button("Hủy", role: .cancel) { }
            } message: {
                Text("Bạn có thể khôi phục lại từ Thùng rác.")
            }
            .confirmationDialog("Xóa vĩnh viễn ghi chú đã chọn?", isPresented: $showBatchEraseConfirmation) {
                Button("Xóa vĩnh viễn \(selectedIDs.count) ghi chú", role: .destructive) {
                    withAccessForSelected {
                        store.deleteForeverMany(selectedIDs)
                        endSelection()
                    }
                }
                Button("Hủy", role: .cancel) { }
            } message: {
                Text("Thao tác này không thể hoàn tác.")
            }
            .onChange(of: scope) { _, _ in endSelection() }
        }
    }

    // An exclusive gesture makes long-press select the card without opening it.
    // Both normal text notes and checklists use this same card component.
    private func noteTile(_ note: MemoNote) -> some View {
        ZStack(alignment: .topTrailing) {
            NoteCardView(note: note, compact: !gridMode)
            if selecting {
                Image(systemName: selectedIDs.contains(note.id) ? "checkmark.circle.fill" : "circle")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(selectedIDs.contains(note.id) ? Color.orange : Color.gray)
                    .padding(9)
                    .background(.white.opacity(0.92), in: Circle())
                    .padding(6)
                    .allowsHitTesting(false)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: 18))
        .gesture(
            LongPressGesture(minimumDuration: 0.48)
                .exclusively(before: TapGesture())
                .onEnded { gesture in
                    switch gesture {
                    case .first(true):
                        beginSelection(note.id)
                    case .second:
                        if selecting { toggleSelection(note.id) }
                        else { open(note) }
                    default: break
                    }
                }
        )
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(selecting ? "Chạm để chọn hoặc bỏ chọn" : "Chạm để mở; nhấn giữ để chọn nhiều ghi chú")
        .accessibilityAction(named: Text("Chọn ghi chú")) { beginSelection(note.id) }
    }

    private var topBar: some View {
        VStack(spacing: 0) {
            if selecting {
                HStack(spacing: 10) {
                    Button { endSelection() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel("Thoát chọn nhiều")
                    Text("Đã chọn \(selectedIDs.count)")
                        .font(.system(size: 20 * factor, weight: .bold, design: .rounded))
                    Spacer()
                    Button("Xong") { endSelection() }
                        .font(.system(size: 15 * factor, weight: .semibold))
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 5)

                selectionActions
                    .padding(.horizontal, 12)
                    .padding(.bottom, 11)
                Divider()
            } else {
                HStack(spacing: 10) {
                    Image(systemName: "note.text")
                        .font(.system(size: 23 * factor))
                        .foregroundStyle(.orange)
                    Text("Ghi Chú Màu")
                        .font(.system(size: 24 * factor, weight: .bold, design: .rounded))
                        .lineLimit(1).minimumScaleFactor(0.7)
                    Spacer(minLength: 3)
                    Button { gridMode.toggle() } label: {
                        Image(systemName: gridMode ? "list.bullet" : "square.grid.2x2")
                            .font(.title3)
                    }
                    if !visible.isEmpty {
                        Button("Chọn") { selecting = true }
                            .font(.system(size: 15 * factor, weight: .semibold))
                    }
                    Menu {
                        Button { showNewLabel = true } label: { Label("Thêm nhãn", systemImage: "tag") }
                        Button { scope = .pinned } label: { Label("Đã ghim", systemImage: "pin") }
                        Button { scope = .archived } label: { Label("Lưu trữ", systemImage: "archivebox") }
                        Button { scope = .trash } label: { Label("Thùng rác", systemImage: "trash") }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title3)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 12)
            }
        }
    }

    // The action buttons appear ABOVE the note list only while multi-select is active.
    // Each button uses a symbol instead of a long title to fit on an iPhone screen.
    private var selectionActions: some View {
        HStack(spacing: 0) {
            if scope == .trash {
                selectionButton("arrow.uturn.backward", label: "Khôi phục") {
                    performForSelection { store.restoreMany($0) }
                }
                selectionButton("trash.slash", label: "Xóa vĩnh viễn", destructive: true) {
                    showBatchEraseConfirmation = true
                }
            } else {
                Menu {
                    Button { performForSelection { store.pinMany($0, pinned: true) } } label: {
                        Label("Ghim", systemImage: "pin.fill")
                    }
                    Button { performForSelection { store.pinMany($0, pinned: false) } } label: {
                        Label("Bỏ ghim", systemImage: "pin.slash")
                    }
                } label: {
                    selectionSymbol("pin.fill")
                }
                .accessibilityLabel("Ghim hoặc bỏ ghim đã chọn")
                .disabled(selectedIDs.isEmpty)

                Menu {
                    Button { performForSelection { store.lockMany($0, locked: true) } } label: {
                        Label("Khóa", systemImage: "lock.fill")
                    }
                    Button { performForSelection { store.lockMany($0, locked: false) } } label: {
                        Label("Bỏ khóa", systemImage: "lock.open")
                    }
                } label: {
                    selectionSymbol("lock.fill")
                }
                .accessibilityLabel("Khóa hoặc bỏ khóa đã chọn")
                .disabled(selectedIDs.isEmpty)

                Menu {
                    Button("Không có nhãn") { performForSelection { store.labelMany($0, labelID: nil) } }
                    ForEach(store.labels) { label in
                        Button(label.name) { performForSelection { store.labelMany($0, labelID: label.id) } }
                    }
                } label: {
                    selectionSymbol("tag.fill")
                }
                .accessibilityLabel("Đặt nhãn cho ghi chú đã chọn")
                .disabled(selectedIDs.isEmpty)

                selectionButton(scope == .archived ? "tray.and.arrow.up" : "archivebox", label: scope == .archived ? "Bỏ lưu trữ" : "Lưu trữ") {
                    performForSelection { store.archiveMany($0, archived: scope != .archived) }
                }
                selectionButton("trash", label: "Chuyển vào thùng rác", destructive: true) {
                    showBatchTrashConfirmation = true
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func selectionSymbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 21, weight: .medium))
            .foregroundStyle(selectedIDs.isEmpty ? Color.gray : Color.orange)
            .frame(maxWidth: .infinity, minHeight: 43)
            .contentShape(Rectangle())
    }

    private func selectionButton(_ symbol: String, label: String, destructive: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(selectedIDs.isEmpty ? Color.gray : (destructive ? Color.red : Color.orange))
                .frame(maxWidth: .infinity, minHeight: 43)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .disabled(selectedIDs.isEmpty)
    }

    // Combined actions from v1.3. This bar is intentionally shown in addition
    // to the quick icon toolbar above the list while selecting multiple notes.
    private var bulkActionBar: some View {
        HStack(spacing: 12) {
            Text("\(selectedIDs.count) đã chọn")
                .font(.system(size: 14 * factor, weight: .semibold))
                .lineLimit(1)
            Spacer(minLength: 4)

            if scope == .trash {
                Button("Khôi phục") {
                    performForSelection { store.restoreMany($0) }
                }
                .disabled(selectedIDs.isEmpty)
                Button(role: .destructive) { showBatchEraseConfirmation = true } label: {
                    Image(systemName: "trash.slash")
                }
                .accessibilityLabel("Xóa vĩnh viễn")
                .disabled(selectedIDs.isEmpty)
            } else {
                Menu {
                    Button { performForSelection { store.pinMany($0, pinned: true) } } label: {
                        Label("Ghim", systemImage: "pin.fill")
                    }
                    Button { performForSelection { store.pinMany($0, pinned: false) } } label: {
                        Label("Bỏ ghim", systemImage: "pin.slash")
                    }
                    Button { performForSelection { store.lockMany($0, locked: true) } } label: {
                        Label("Khóa ghi chú", systemImage: "lock.fill")
                    }
                    Button { performForSelection { store.lockMany($0, locked: false) } } label: {
                        Label("Bỏ khóa", systemImage: "lock.open")
                    }
                    Menu("Đặt nhãn") {
                        Button("Không có nhãn") {
                            performForSelection { store.labelMany($0, labelID: nil) }
                        }
                        ForEach(store.labels) { label in
                            Button(label.name) {
                                performForSelection { store.labelMany($0, labelID: label.id) }
                            }
                        }
                    }
                    Button {
                        performForSelection { store.archiveMany($0, archived: scope != .archived) }
                    } label: {
                        Label(scope == .archived ? "Bỏ lưu trữ" : "Lưu trữ", systemImage: "archivebox")
                    }
                    Divider()
                    Button(role: .destructive) { showBatchTrashConfirmation = true } label: {
                        Label("Chuyển vào thùng rác", systemImage: "trash")
                    }
                } label: {
                    Label("Thao tác", systemImage: "ellipsis.circle.fill")
                        .font(.system(size: 14 * factor, weight: .semibold))
                }
                .disabled(selectedIDs.isEmpty)
            }
            // An explicit way to leave multi-select without using the top X.
            Button("Bỏ chọn") { endSelection() }
                .font(.system(size: 14 * factor, weight: .medium))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background(.regularMaterial)
    }

    private var listOptions: some View {
        HStack(spacing: 10) {
            Text(selecting ? "Đã chọn \(selectedIDs.count) / \(visible.count)" : "\(visible.count) ghi chú")
                .font(.system(size: 13 * factor, weight: .semibold))
                .foregroundStyle(.secondary)
            Spacer()
            if selecting {
                Button(!selectedIDs.isEmpty && selectedIDs.count == visible.count ? "Bỏ chọn" : "Chọn tất cả") {
                    if !selectedIDs.isEmpty && selectedIDs.count == visible.count {
                        endSelection()
                    } else {
                        selectedIDs = Set(visible.map(\.id))
                    }
                }
                .font(.system(size: 13 * factor))
            } else {
                Menu {
                    Button { sortOrder = "modified" } label: {
                        Label("Mới chỉnh sửa", systemImage: sortOrder == "modified" ? "checkmark.circle.fill" : "clock")
                    }
                    Button { sortOrder = "created" } label: {
                        Label("Mới tạo", systemImage: sortOrder == "created" ? "checkmark.circle.fill" : "calendar")
                    }
                    Button { sortOrder = "title" } label: {
                        Label("Tên A–Z", systemImage: sortOrder == "title" ? "checkmark.circle.fill" : "textformat.abc")
                    }
                } label: {
                    Label("Sắp xếp", systemImage: "arrow.up.arrow.down")
                        .font(.system(size: 13 * factor, weight: .medium))
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 1)
        .padding(.bottom, 7)
    }

    private var searchField: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Tìm cả tiếng Việt không dấu...", text: $query)
                .font(.system(size: 16 * factor))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                }
            }
        }
        .padding(11)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 15)
        .padding(.bottom, 12)
    }

    private var labelTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterPill("Tất cả", for: .all)
                ForEach(store.labels) { label in
                    filterPill(label.name, for: .label(label.id), color: label.color.background)
                }
                filterPill("Đã ghim", for: .pinned)
                filterPill("Lưu trữ", for: .archived)
                filterPill("Thùng rác", for: .trash)
                Button { showNewLabel = true } label: {
                    Image(systemName: "plus.circle")
                        .font(.title3).padding(.horizontal, 6)
                }
            }
            .padding(.horizontal, 15)
            .padding(.bottom, 12)
        }
    }

    private func filterPill(_ title: String, for target: NoteScope, color: Color? = nil) -> some View {
        let selected = scope == target
        return Button { scope = target } label: {
            Text(title)
                .font(.system(size: 14 * factor, weight: selected ? .semibold : .medium))
                .foregroundStyle(selected ? .white : Color.primary)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(selected ? Color.orange : (color ?? Color(uiColor: .secondarySystemGroupedBackground)), in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private var createButtons: some View {
        HStack(spacing: 10) {
            Spacer(minLength: 0)
            Button { create(.checklist) } label: {
                Label("Việc cần làm", systemImage: "checklist")
                    .font(.system(size: 14 * factor, weight: .semibold))
                    .foregroundStyle(.orange)
                    .padding(.horizontal, 13)
                    .frame(height: 49)
                    .background(.regularMaterial, in: Capsule())
                    .overlay(Capsule().strokeBorder(.orange.opacity(0.45)))
            }
            Button { create(.text) } label: {
                Label("Ghi chú mới", systemImage: "square.and.pencil")
                    .font(.system(size: 14 * factor, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 13)
                    .frame(height: 49)
                    .background(.orange, in: Capsule())
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
    }

    private func create(_ kind: NoteKind) {
        let labelID: UUID?
        if case .label(let id) = scope { labelID = id } else { labelID = nil }
        var newNote = store.create(kind: kind, labelID: labelID)
        if scope == .pinned { newNote.isPinned = true }
        openedNote = newNote
    }

    private func open(_ note: MemoNote) {
        withAccess(for: note) { openedNote = note }
    }

    private func beginSelection(_ id: UUID) {
        if !selecting {
            withAnimation(.easeInOut(duration: 0.18)) { selecting = true }
        }
        selectedIDs.insert(id)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    private func toggleSelection(_ id: UUID) {
        if selectedIDs.contains(id) {
            selectedIDs.remove(id)
            // Tapping the last checked note again leaves multi-select mode.
            // Works the same way for regular notes and checklists.
            if selectedIDs.isEmpty { endSelection() }
        } else {
            selectedIDs.insert(id)
        }
    }

    private func endSelection() {
        selectedIDs.removeAll()
        selecting = false
    }

    private func withAccess(for note: MemoNote, perform: @escaping () -> Void) {
        guard note.isLocked else { perform(); return }
        NoteAccess.authenticate(reason: "Xác thực để thao tác với ghi chú đã khóa") { success in
            if success { perform() } else { showAuthError = true }
        }
    }

    private func withAccessForSelected(perform: @escaping () -> Void) {
        let containsLocked = store.notes.contains { selectedIDs.contains($0.id) && $0.isLocked }
        guard containsLocked else { perform(); return }
        NoteAccess.authenticate(reason: "Xác thực để thay đổi các ghi chú đã khóa") { success in
            if success { perform() } else { showAuthError = true }
        }
    }

    private func performForSelection(_ action: @escaping (Set<UUID>) -> Void) {
        let ids = selectedIDs
        guard !ids.isEmpty else { return }
        withAccessForSelected {
            action(ids)
            endSelection()
        }
    }
}
