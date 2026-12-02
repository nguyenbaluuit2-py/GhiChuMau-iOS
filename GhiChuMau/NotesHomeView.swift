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
    @State private var showAuthError = false
    // This is a lightweight, in-place pop-up. No sheet, context-menu scrim,
    // background dimming or layout transition is involved.
    @State private var showBulkPopup = false
    @State private var bulkPopupPage: BulkPopupPage = .main
    @State private var utilityPopup: UtilityPopup?
    @FocusState private var searchFocused: Bool
    // Independent anchors for every menu trigger; avoids cross-wiring the top
    // action icons to the floating bottom button.
    @State private var popupAnchors: [HomePopupAnchor: CGRect] = [:]
    @State private var activeBulkAnchor: HomePopupAnchor = .floating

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
                    .scrollDismissesKeyboard(.interactively)
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .safeAreaInset(edge: .bottom) {
                if selecting {
                    selectionBottomControls
                } else if scope != .trash {
                    createButtons
                }
            }
            .onPreferenceChange(HomePopupAnchorKey.self) { newAnchors in
                // Includes triggers inside the safe-area footer.
                if popupAnchors != newAnchors { popupAnchors = newAnchors }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $openedNote) { note in
                NoteEditorView(note: note, isNew: store.find(note.id) == nil)
                    .environmentObject(store)
            }
            .overlay { utilityPopupOverlay }
            .overlay { bulkPopupOverlay }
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
            .onChange(of: scope) { _, _ in endSelection() }
        }
    }

    // An exclusive gesture makes long-press select the card without opening it.
    // Both normal text notes and checklists use this same card component.
    private func noteTile(_ note: MemoNote) -> some View {
        ZStack(alignment: .topTrailing) {
            NoteCardView(note: note, compact: !gridMode, showPin: !selecting)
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
        .accessibilityAddTraits(selecting && selectedIDs.contains(note.id) ? .isSelected : [])
        .accessibilityValue(selecting ? (selectedIDs.contains(note.id) ? "Đã chọn" : "Chưa chọn") : "")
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
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(gridMode ? "Xem dạng danh sách" : "Xem dạng lưới")
                    if !visible.isEmpty {
                        Button {
                            dismissKeyboard()
                            selecting = true
                        } label: {
                            Image(systemName: "checkmark.circle")
                                .font(.title3)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .accessibilityLabel("Chọn nhiều ghi chú")
                    }
                    Button {
                        dismissKeyboard()
                        utilityPopup = .more
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title3)
                            .frame(width: 44, height: 44)
                    }
                    .homePopupAnchor(.more)
                    .accessibilityLabel("Menu ghi chú")
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 12)
            }
        }
        .buttonStyle(QuietTapStyle())
    }

    // All shortcuts use non-dimming buttons. Their submenus share the small
    // in-place pop-up rather than native Menu/confirmationDialog overlays.
    private var selectionActions: some View {
        HStack(spacing: 0) {
            if scope == .trash {
                selectionButton("arrow.uturn.backward", label: "Khôi phục", anchor: .restore) {
                    executeBulkAction(.restore)
                }
                selectionButton("trash.slash", label: "Xóa vĩnh viễn", anchor: .erase,
                                destructive: true) {
                    presentBulkPopup(.confirmErase, from: .erase)
                }
            } else {
                selectionButton("pin.fill", label: "Ghim hoặc bỏ ghim", anchor: .pin) {
                    presentBulkPopup(.pin, from: .pin)
                }
                selectionButton("lock.fill", label: "Khóa hoặc bỏ khóa", anchor: .lock) {
                    presentBulkPopup(.lock, from: .lock)
                }
                selectionButton("tag.fill", label: "Gắn nhãn", anchor: .label) {
                    presentBulkPopup(.labels, from: .label)
                }
                selectionButton(scope == .archived ? "tray.and.arrow.up" : "archivebox",
                                label: scope == .archived ? "Bỏ lưu trữ" : "Lưu trữ", anchor: .archive) {
                    executeBulkAction(.archive(scope != .archived))
                }
                selectionButton("trash", label: "Chuyển vào thùng rác", anchor: .trash,
                                destructive: true) {
                    presentBulkPopup(.confirmTrash, from: .trash)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func utilityPopupCard(_ kind: UtilityPopup) -> some View {
        NotesPopupPanel(title: kind == .more ? "Mục ghi chú" : "Sắp xếp", width: 283,
                        onClose: { utilityPopup = nil }) {
            if kind == .more {
                popupRow("Thêm nhãn", icon: "tag") {
                    utilityPopup = nil
                    showNewLabel = true
                }
                popupRow("Đã ghim", icon: "pin") { setScopeFromUtility(.pinned) }
                popupRow("Lưu trữ", icon: "archivebox") { setScopeFromUtility(.archived) }
                popupRow("Thùng rác", icon: "trash") { setScopeFromUtility(.trash) }
            } else {
                popupRow("Mới chỉnh sửa", icon: sortOrder == "modified" ? "checkmark.circle.fill" : "clock") {
                    sortOrder = "modified"
                    utilityPopup = nil
                }
                popupRow("Mới tạo", icon: sortOrder == "created" ? "checkmark.circle.fill" : "calendar") {
                    sortOrder = "created"
                    utilityPopup = nil
                }
                popupRow("Tên A–Z", icon: sortOrder == "title" ? "checkmark.circle.fill" : "textformat.abc") {
                    sortOrder = "title"
                    utilityPopup = nil
                }
            }
        }
    }

    private func setScopeFromUtility(_ newScope: NoteScope) {
        dismissKeyboard()
        utilityPopup = nil
        scope = newScope
    }

    private func selectionButton(_ symbol: String, label: String, anchor: HomePopupAnchor,
                                 destructive: Bool = false,
                                 action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(selectedIDs.isEmpty ? Color.gray : (destructive ? Color.red : Color.orange))
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .homePopupAnchor(anchor)
        .buttonStyle(QuietTapStyle())
        .accessibilityLabel(label)
        .disabled(selectedIDs.isEmpty)
    }

    // The floating circular button is OUTSIDE and ABOVE the footer bar.
    // The footer itself contains only the selection count and "Bỏ chọn".
    private var selectionBottomControls: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button { presentBulkPopup(.main, from: .floating) } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 23, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 53, height: 53)
                        .background(Color.orange, in: Circle())
                        .contentShape(Circle())
                        .shadow(color: .black.opacity(0.12), radius: 5, y: 2)
                }
                .homePopupAnchor(.floating)
                .buttonStyle(QuietTapStyle())
                .accessibilityLabel("Thao tác")
                .accessibilityHint("Mở menu thao tác với ghi chú được chọn")
                .disabled(selectedIDs.isEmpty)
            }
            .padding(.trailing, 24)
            .padding(.bottom, 13)

            HStack(spacing: 12) {
                Text("\(selectedIDs.count) đã chọn")
                    .font(.system(size: 14 * factor, weight: .semibold))
                    .foregroundStyle(.primary)
                Spacer()
                Button("Bỏ chọn") { endSelection() }
                    .font(.system(size: 14 * factor, weight: .semibold))
                    .foregroundStyle(.orange)
                    .frame(minWidth: 76, minHeight: 44)
                    .contentShape(Rectangle())
                    .buttonStyle(QuietTapStyle())
                    .accessibilityLabel("Bỏ chọn tất cả và thoát")
            }
            .padding(.horizontal, 20)
            .frame(height: 50)
            .background(Color(uiColor: .systemGroupedBackground))
            .overlay(alignment: .top) { Divider() }
        }
    }

    private func presentBulkPopup(_ page: BulkPopupPage, from anchor: HomePopupAnchor) {
        guard selecting, !selectedIDs.isEmpty else { return }
        dismissKeyboard()
        activeBulkAnchor = anchor
        bulkPopupPage = page
        showBulkPopup = true
    }

    // Both top icon actions and the floating button use the very same popup.
    // Height is intrinsic for short menus; only long label lists scroll.
    private var bulkPopupCard: some View {
        NotesPopupPanel(
            title: bulkPopupTitle,
            width: 283,
            onBack: bulkPopupPage == .main ? nil : { bulkPopupPage = .main },
            onClose: { showBulkPopup = false }
        ) {
            if bulkPopupNeedsScroll {
                ScrollView {
                    VStack(spacing: 0) { bulkPopupRows }
                }
                .frame(height: min(CGFloat(store.labels.count + 1) * 47, 329))
            } else {
                VStack(spacing: 0) { bulkPopupRows }
            }
        }
    }

    private var bulkPopupTitle: String {
        switch bulkPopupPage {
        case .main: return "Thao tác (\(selectedIDs.count))"
        case .pin: return "Ghim ghi chú"
        case .lock: return "Khóa ghi chú"
        case .labels: return "Chọn nhãn"
        case .confirmTrash: return "Chuyển vào thùng rác?"
        case .confirmErase: return "Xóa vĩnh viễn?"
        }
    }

    @ViewBuilder private var bulkPopupRows: some View {
        switch bulkPopupPage {
        case .main:
            if scope == .trash {
                popupRow("Khôi phục", icon: "arrow.uturn.backward") {
                    executeBulkAction(.restore)
                }
                popupRow("Xóa vĩnh viễn", icon: "trash.slash", destructive: true) {
                    bulkPopupPage = .confirmErase
                }
            } else {
                popupRow("Ghim / bỏ ghim", icon: "pin.fill") { bulkPopupPage = .pin }
                popupRow("Khóa / bỏ khóa", icon: "lock.fill") { bulkPopupPage = .lock }
                popupRow("Gắn nhãn", icon: "tag.fill") { bulkPopupPage = .labels }
                popupRow(scope == .archived ? "Bỏ lưu trữ" : "Lưu trữ",
                         icon: scope == .archived ? "tray.and.arrow.up" : "archivebox") {
                    executeBulkAction(.archive(scope != .archived))
                }
                popupRow("Chuyển vào thùng rác", icon: "trash", destructive: true) {
                    bulkPopupPage = .confirmTrash
                }
            }
        case .pin:
            popupRow("Ghim lên đầu", icon: "pin.fill") { executeBulkAction(.pin(true)) }
            popupRow("Bỏ ghim", icon: "pin.slash") { executeBulkAction(.pin(false)) }
        case .lock:
            popupRow("Khóa ghi chú", icon: "lock.fill") { executeBulkAction(.lock(true)) }
            popupRow("Bỏ khóa", icon: "lock.open") { executeBulkAction(.lock(false)) }
        case .labels:
            popupRow("Không có nhãn", icon: "tag.slash") {
                executeBulkAction(.label(nil))
            }
            ForEach(store.labels) { label in
                popupRow(label.name, icon: "tag") {
                    executeBulkAction(.label(label.id))
                }
            }
        case .confirmTrash:
            Text("Ghi chú đã xóa có thể khôi phục từ Thùng rác.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 15)
                .padding(.vertical, 10)
            popupRow("Chuyển \(selectedIDs.count) ghi chú vào thùng rác",
                     icon: "trash", destructive: true) {
                executeBulkAction(.trash)
            }
            popupRow("Hủy", icon: "xmark") { bulkPopupPage = .main }
        case .confirmErase:
            Text("Thao tác này không thể hoàn tác.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 15)
                .padding(.vertical, 10)
            popupRow("Xóa vĩnh viễn \(selectedIDs.count) ghi chú",
                     icon: "trash.slash", destructive: true) {
                executeBulkAction(.erase)
            }
            popupRow("Hủy", icon: "xmark") { bulkPopupPage = .main }
        }
    }

    private func popupRow(_ title: String, icon: String,
                          destructive: Bool = false,
                          action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .medium))
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .lineLimit(2)
                Spacer(minLength: 0)
            }
            .foregroundStyle(destructive ? Color.red : Color.primary)
            .padding(.horizontal, 15)
            .frame(minHeight: 47)
            .contentShape(Rectangle())
        }
        .buttonStyle(QuietTapStyle())
        .overlay(alignment: .bottom) { Divider().padding(.leading, 49) }
    }


    private var utilityPopupOverlay: some View {
        GeometryReader { geometry in
            if let utilityPopup, !selecting {
                ZStack {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { self.utilityPopup = nil }
                    utilityPopupCard(utilityPopup)
                        .position(popupPosition(
                            size: CGSize(width: 283, height: utilityPopup == .more ? 234 : 187),
                            anchor: popupAnchors[utilityPopup == .more ? .more : .sort],
                            in: geometry,
                            preferAbove: false
                        ))
                }
                .transaction { $0.disablesAnimations = true }
            }
        }
    }

    private var bulkPopupOverlay: some View {
        GeometryReader { geometry in
            if selecting && showBulkPopup {
                ZStack {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { showBulkPopup = false }
                    bulkPopupCard
                        .position(popupPosition(
                            size: CGSize(width: 283, height: bulkPopupHeight),
                            anchor: popupAnchors[activeBulkAnchor],
                            in: geometry,
                            preferAbove: activeBulkAnchor == .floating
                        ))
                }
                .transaction { $0.disablesAnimations = true }
            }
        }
    }

    private var bulkPopupNeedsScroll: Bool {
        bulkPopupPage == .labels && store.labels.count > 5
    }

    private var bulkPopupHeight: CGFloat {
        let header: CGFloat = 46
        switch bulkPopupPage {
        case .main:
            return header + (scope == .trash ? 2 : 5) * 47
        case .pin, .lock:
            return header + 2 * 47
        case .labels:
            return header + min(CGFloat(store.labels.count + 1) * 47, 329)
        case .confirmTrash, .confirmErase:
            return header + 54 + 2 * 47
        }
    }

    // Anchors and container are measured in the same global coordinate space.
    // This also works for the floating button inside safeAreaInset.
    private func popupPosition(size: CGSize, anchor: CGRect?, in proxy: GeometryProxy,
                               preferAbove: Bool) -> CGPoint {
        let overlay = proxy.frame(in: .global)
        let fallback = CGRect(x: overlay.midX, y: overlay.midY, width: 0, height: 0)
        let target = anchor ?? fallback
        let gap: CGFloat = 9
        let margin: CGFloat = 12
        let width = size.width
        let height = size.height

        let above = target.minY - overlay.minY
        let below = overlay.maxY - target.maxY
        let shouldShowAbove: Bool
        if preferAbove {
            shouldShowAbove = above >= height + gap || above >= below
        } else {
            shouldShowAbove = below < height + gap && above > below
        }
        let centerY = shouldShowAbove
            ? target.minY - gap - height / 2
            : target.maxY + gap + height / 2
        let localX = target.midX - overlay.minX
        let localY = centerY - overlay.minY
        return CGPoint(
            x: min(max(width / 2 + margin, localX), max(width / 2 + margin, proxy.size.width - width / 2 - margin)),
            y: min(max(height / 2 + margin, localY), max(height / 2 + margin, proxy.size.height - height / 2 - margin))
        )
    }

    private func dismissKeyboard() {
        searchFocused = false
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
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
                Button {
                    dismissKeyboard()
                    utilityPopup = .sort
                } label: {
                    Label("Sắp xếp", systemImage: "arrow.up.arrow.down")
                        .font(.system(size: 13 * factor, weight: .medium))
                }
                .homePopupAnchor(.sort)
                .accessibilityLabel("Sắp xếp ghi chú")
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 1)
        .padding(.bottom, 7)
        .buttonStyle(QuietTapStyle())
    }

    private var searchField: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Tìm cả tiếng Việt không dấu...", text: $query)
                .font(.system(size: 16 * factor))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($searchFocused)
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
        .buttonStyle(QuietTapStyle())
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
                Button { dismissKeyboard(); showNewLabel = true } label: {
                    Image(systemName: "plus.circle")
                        .font(.title3).padding(.horizontal, 6)
                }
            }
            .padding(.leading, 15)
            .padding(.trailing, 26)
            .padding(.bottom, 12)
        }
        .buttonStyle(QuietTapStyle())
    }

    private func filterPill(_ title: String, for target: NoteScope, color: Color? = nil) -> some View {
        let selected = scope == target
        return Button {
            dismissKeyboard()
            scope = target
        } label: {
            Text(title)
                .font(.system(size: 14 * factor, weight: selected ? .semibold : .medium))
                .lineLimit(1)
                .foregroundStyle(selected ? .white : Color.primary)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(selected ? Color.orange : (color ?? Color(uiColor: .secondarySystemGroupedBackground)), in: Capsule())
        }
        .buttonStyle(QuietTapStyle())
    }

    private var createButtons: some View {
        HStack(spacing: 10) {
            Button { create(.checklist) } label: {
                Label("Việc cần làm", systemImage: "checklist")
                    .font(.system(size: 14 * factor, weight: .semibold))
                    .foregroundStyle(.orange)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                    .frame(maxWidth: .infinity)
                    .frame(height: 49)
                    .background(.regularMaterial, in: Capsule())
                    .overlay(Capsule().strokeBorder(.orange.opacity(0.45)))
            }
            Button { create(.text) } label: {
                Label("Ghi chú mới", systemImage: "square.and.pencil")
                    .font(.system(size: 14 * factor, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                    .frame(maxWidth: .infinity)
                    .frame(height: 49)
                    .background(.orange, in: Capsule())
            }
        }
        .buttonStyle(QuietTapStyle())
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
    }

    private func create(_ kind: NoteKind) {
        dismissKeyboard()
        let labelID: UUID?
        if case .label(let id) = scope { labelID = id } else { labelID = nil }
        var newNote = store.create(kind: kind, labelID: labelID)
        if scope == .pinned { newNote.isPinned = true }
        openedNote = newNote
    }

    private func open(_ note: MemoNote) {
        dismissKeyboard()
        withAccess(for: note) { openedNote = note }
    }

    private func beginSelection(_ id: UUID) {
        dismissKeyboard()
        utilityPopup = nil
        if !selecting { selecting = true }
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
        dismissKeyboard()
        selectedIDs.removeAll()
        selecting = false
        showBulkPopup = false
        bulkPopupPage = .main
        utilityPopup = nil
    }

    // Perform a real data operation, then exit selection. Showing/dismissing
    // the pop-up itself never changes the note data or modified timestamps.
    private func executeBulkAction(_ operation: BulkOperation) {
        let ids = selectedIDs
        guard !ids.isEmpty else { return }
        showBulkPopup = false
        withAccessForSelected {
            switch operation {
            case .pin(let pinned): store.pinMany(ids, pinned: pinned)
            case .lock(let locked): store.lockMany(ids, locked: locked)
            case .label(let id): store.labelMany(ids, labelID: id)
            case .archive(let archived): store.archiveMany(ids, archived: archived)
            case .trash: store.trashMany(ids)
            case .restore: store.restoreMany(ids)
            case .erase: store.deleteForeverMany(ids)
            }
            endSelection()
        }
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


// MARK: - Non-dimming, instantaneous batch action popup

private enum BulkPopupPage: Equatable {
    case main, pin, lock, labels, confirmTrash, confirmErase
}

private enum BulkOperation {
    case pin(Bool)
    case lock(Bool)
    case label(UUID?)
    case archive(Bool)
    case trash, restore, erase
}

// Suppress iOS's default pressed-state tint/darkening for the batch controls.
// This style also does not introduce any implicit animations.
private struct QuietTapStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}

private enum UtilityPopup: Equatable {
    case more, sort
}

// A distinct preference entry per button prevents the last rendered button from
// overriding the frame used by Ghim, Khóa, Nhãn, and Xóa.
private enum HomePopupAnchor: Hashable {
    case more, sort, floating, pin, lock, label, archive, trash, restore, erase
}

private struct HomePopupAnchorKey: PreferenceKey {
    static var defaultValue: [HomePopupAnchor: CGRect] = [:]

    static func reduce(value: inout [HomePopupAnchor: CGRect],
                       nextValue: () -> [HomePopupAnchor: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, newer in newer })
    }
}

private extension View {
    func homePopupAnchor(_ anchor: HomePopupAnchor) -> some View {
        background(
            GeometryReader { proxy in
                Color.clear.preference(
                    key: HomePopupAnchorKey.self,
                    value: [anchor: proxy.frame(in: .global)]
                )
            }
        )
    }
}

// One visual system for every custom menu: same header, rows, corners and
// shadows. It never reserves more vertical space than its contents need.
private struct NotesPopupPanel<Content: View>: View {
    let title: String
    let width: CGFloat
    let onBack: (() -> Void)?
    let onClose: () -> Void
    let content: Content

    init(title: String, width: CGFloat, onBack: (() -> Void)? = nil,
         onClose: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.title = title
        self.width = width
        self.onBack = onBack
        self.onClose = onClose
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 9) {
                if let onBack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .semibold))
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(QuietTapStyle())
                }
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(1)
                Spacer(minLength: 0)
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(QuietTapStyle())
                .accessibilityLabel("Đóng popup")
            }
            .foregroundStyle(.primary)
            .padding(.horizontal, 6)
            .frame(height: 46)
            Divider()
            content
        }
        .frame(width: width)
        .fixedSize(horizontal: false, vertical: true)
        .background(Color(uiColor: .secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous)
            .strokeBorder(Color.primary.opacity(0.08)))
        .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
    }
}
