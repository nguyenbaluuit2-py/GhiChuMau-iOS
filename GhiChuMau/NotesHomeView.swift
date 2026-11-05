import SwiftUI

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
    @State private var showNewLabel = false
    @State private var newLabelName = ""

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
            return inScope && (query.isEmpty || note.searchText.localizedCaseInsensitiveContains(query))
        }
        .sorted { first, second in
            if first.isPinned != second.isPinned && scope != .trash { return first.isPinned }
            switch sortOrder {
            case "created":
                return first.createdAt > second.createdAt
            case "title":
                return first.title.localizedStandardCompare(second.title) == .orderedAscending
            default:
                return first.modifiedAt > second.modifiedAt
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
                        description: Text(query.isEmpty ? "Chạm dấu + để tạo ghi chú đầu tiên" : "Thử từ khóa khác")
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(
                            columns: gridMode ? [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)] : [GridItem(.flexible())],
                            spacing: 12
                        ) {
                            ForEach(visible) { note in
                                Button { openedNote = note } label: {
                                    NoteCardView(note: note, compact: !gridMode)
                                }
                                .buttonStyle(.plain)
                                .contextMenu { contextMenu(for: note) }
                            }
                        }
                        .padding(14)
                    }
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .safeAreaInset(edge: .bottom, alignment: .trailing) {
                if scope != .trash {
                    Menu {
                        Button { create(.text) } label: {
                            Label("Ghi chú mới", systemImage: "square.and.pencil")
                        }
                        Button { create(.checklist) } label: {
                            Label("Danh sách việc cần làm", systemImage: "checklist")
                        }
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 23, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 60, height: 60)
                            .background(.orange, in: Circle())
                            .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
                    }
                    .padding(.trailing, 22)
                    .padding(.bottom, 12)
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
                Button("Thêm") {
                    store.addLabel(newLabelName)
                    newLabelName = ""
                }
            } message: {
                Text("Nhãn sẽ xuất hiện thành thẻ để phân loại ghi chú.")
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            Image(systemName: "note.text")
                .font(.title2)
                .foregroundStyle(.orange)
            Text("Ghi Chú Màu")
                .font(.system(size: 25, weight: .bold, design: .rounded))
            Spacer()
            Button { gridMode.toggle() } label: {
                Image(systemName: gridMode ? "list.bullet" : "square.grid.2x2")
                    .font(.title3)
            }
            Menu {
                Button { showNewLabel = true } label: {
                    Label("Thêm nhãn", systemImage: "tag")
                }
                Button { scope = .pinned } label: {
                    Label("Đã ghim", systemImage: "pin")
                }
                Button { scope = .archived } label: {
                    Label("Lưu trữ", systemImage: "archivebox")
                }
                Button { scope = .trash } label: {
                    Label("Thùng rác", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }

    private var listOptions: some View {
        HStack(spacing: 10) {
            Text("\(visible.count) ghi chú")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            Spacer()
            Menu {
                Button {
                    sortOrder = "modified"
                } label: {
                    Label("Mới chỉnh sửa", systemImage: sortOrder == "modified" ? "checkmark.circle.fill" : "clock")
                }
                Button {
                    sortOrder = "created"
                } label: {
                    Label("Mới tạo", systemImage: sortOrder == "created" ? "checkmark.circle.fill" : "calendar")
                }
                Button {
                    sortOrder = "title"
                } label: {
                    Label("Tên A–Z", systemImage: sortOrder == "title" ? "checkmark.circle.fill" : "textformat.abc")
                }
            } label: {
                Label("Sắp xếp", systemImage: "arrow.up.arrow.down")
                    .font(.subheadline.weight(.medium))
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 1)
        .padding(.bottom, 7)
    }

    private var searchField: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Tìm trong ghi chú...", text: $query)
                .textInputAutocapitalization(.never)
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
                .font(.subheadline.weight(selected ? .semibold : .medium))
                .foregroundStyle(selected ? .white : Color.primary)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(selected ? Color.orange : (color ?? Color(uiColor: .secondarySystemGroupedBackground)), in: Capsule())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func contextMenu(for note: MemoNote) -> some View {
        if note.deletedAt != nil {
            Button { store.restore(note) } label: { Label("Khôi phục", systemImage: "arrow.uturn.backward") }
            Button(role: .destructive) { store.deleteForever(note) } label: { Label("Xóa vĩnh viễn", systemImage: "trash") }
        } else {
            Button { store.setPinned(note, to: !note.isPinned) } label: {
                Label(note.isPinned ? "Bỏ ghim" : "Ghim", systemImage: "pin")
            }
            Button { store.archive(note) } label: {
                Label(note.isArchived ? "Bỏ lưu trữ" : "Lưu trữ", systemImage: "archivebox")
            }
            Button(role: .destructive) { store.moveToTrash(note) } label: {
                Label("Chuyển vào thùng rác", systemImage: "trash")
            }
        }
    }

    private func create(_ kind: NoteKind) {
        let labelID: UUID?
        if case .label(let id) = scope { labelID = id } else { labelID = nil }
        openedNote = store.create(kind: kind, labelID: labelID)
    }
}
