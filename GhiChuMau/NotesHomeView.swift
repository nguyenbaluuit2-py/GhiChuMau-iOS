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
    @State private var selecting = false
    @State private var selectedIDs: Set<UUID> = []
    @State private var showAuthError = false

    // Lightweight, non-dimming anchored popups.
    @State private var showBulkPopup = false
    @State private var bulkPopupPage: BulkPopupPage = .pin
    @State private var utilityPopup: UtilityPopup?
    @FocusState private var searchFocused: Bool
    @State private var popupAnchors: [HomePopupAnchor: CGRect] = [:]
    @State private var activeBulkAnchor: HomePopupAnchor = .pin
    @State private var utilityPopupSize: CGSize = .zero
    @State private var bulkPopupSize: CGSize = .zero

    private var factor: CGFloat { GCMDesign.textScale(uiTextScale) }

    // Keep the empty state truthful for each filter; Trash and Archive do not show create buttons.
    private var emptyStateTitle: String {
        if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Không tìm thấy ghi chú" }
        switch scope {
        case .all: return "Chưa có ghi chú"
        case .pinned: return "Chưa có ghi chú được ghim"
        case .archived: return "Chưa có ghi chú lưu trữ"
        case .trash: return "Thùng rác trống"
        case .label: return "Chưa có ghi chú trong nhãn này"
        }
    }

    private var emptyStateSymbol: String {
        if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "magnifyingglass" }
        switch scope {
        case .all: return "note.text.badge.plus"
        case .pinned: return "pin"
        case .archived: return "archivebox"
        case .trash: return "trash"
        case .label: return "tag"
        }
    }

    private var emptyStateDescription: String {
        if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Hãy thử từ khóa khác. Nội dung ghi chú đã khóa không xuất hiện trong tìm kiếm."
        }
        switch scope {
        case .all: return "Nhấn dấu cộng bên dưới để tạo ghi chú hoặc danh sách việc cần làm."
        case .pinned: return "Nhấn giữ ghi chú để chọn và ghim lên đầu."
        case .archived: return "Các ghi chú đã lưu trữ sẽ xuất hiện tại đây."
        case .trash: return "Ghi chú đã chuyển vào thùng rác sẽ xuất hiện tại đây."
        case .label: return "Nhấn dấu cộng để thêm ghi chú mới vào nhãn đang mở."
        }
    }

    private var canCreateInCurrentScope: Bool {
        scope != .trash && scope != .archived
    }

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

    private var allVisibleSelected: Bool {
        !visible.isEmpty && selectedIDs.count == visible.count
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                topBar
                searchField
                labelTabs
                ScrollView {
                    VStack(spacing: 0) {
                        listOptions
                        if visible.isEmpty {
                            GCMEmptyMessage(symbol: emptyStateSymbol,
                                            title: emptyStateTitle,
                                            detail: emptyStateDescription)
                                .frame(maxWidth: .infinity, minHeight: 240)
                        } else {
                            LazyVGrid(
                                columns: gridMode
                                    ? [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
                                    : [GridItem(.flexible())],
                                spacing: 12
                            ) {
                                ForEach(visible) { note in
                                    noteTile(note)
                                }
                            }
                            .padding(.horizontal, GCMDesign.pageInset)
                            .padding(.top, 4)
                            .padding(.bottom, 16)
                        }
                    }
                    .padding(.bottom, selecting ? 92 : (canCreateInCurrentScope ? 84 : 16))
                }
                .scrollDismissesKeyboard(.interactively)
                .overlay(alignment: .bottom) {
                    if selecting {
                        selectionBottomBar
                    } else if canCreateInCurrentScope && !searchFocused {
                        createButton
                    }
                }
            }
            .background(GCMDesign.canvas)
            .onPreferenceChange(HomePopupAnchorKey.self) { newAnchors in
                if popupAnchors != newAnchors { popupAnchors = newAnchors }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $openedNote) { note in
                NoteEditorView(note: note, isNew: store.find(note.id) == nil)
                    .environmentObject(store)
            }
            .sheet(isPresented: $showNewLabel) {
                GCMNewLabelSheet { name, color in
                    store.addLabel(name, color: color)
                }
            }
            .overlay { utilityPopupOverlay }
            .overlay { bulkPopupOverlay }
            .alert("Không thể xác thực", isPresented: $showAuthError) {
                Button("Đóng", role: .cancel) { }
            } message: {
                Text("Hãy mở khóa iPhone bằng Face ID hoặc mật mã và thử lại.")
            }
            .onChange(of: scope) { _, _ in endSelection() }
            .onChange(of: store.labels) { _, labels in
                if case .label(let id) = scope, !labels.contains(where: { $0.id == id }) {
                    scope = .all
                }
            }
        }
    }

    // Separate tap & long-press modifiers let ScrollView drag gestures scroll smoothly.
    private func noteTile(_ note: MemoNote) -> some View {
        let isSelected = selectedIDs.contains(note.id)
        return NoteCardView(
            note: note,
            compact: !gridMode,
            showPin: !selecting,
            labelName: store.labels.first(where: { $0.id == note.labelID })?.name,
            selecting: selecting,
            isSelected: isSelected
        )
        .contentShape(RoundedRectangle(cornerRadius: GCMDesign.cardRadius, style: .continuous))
        .onTapGesture {
            if selecting {
                toggleSelection(note.id)
            } else {
                open(note)
            }
        }
        .onLongPressGesture(minimumDuration: 0.45) {
            beginSelection(note.id)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAddTraits(selecting && isSelected ? .isSelected : [])
        .accessibilityValue(selecting ? (isSelected ? "Đã chọn" : "Chưa chọn") : "")
        .accessibilityHint(selecting ? "Chạm để chọn hoặc bỏ chọn" : "Chạm để mở; nhấn giữ để chọn nhiều ghi chú")
        .accessibilityAction(named: Text("Chọn ghi chú")) { beginSelection(note.id) }
    }

    private var topBar: some View {
        VStack(spacing: 0) {
            if selecting {
                HStack(spacing: 8) {
                    Button(allVisibleSelected ? "Bỏ hết" : "Chọn tất cả") {
                        if allVisibleSelected {
                            selectedIDs.removeAll()
                        } else {
                            selectedIDs = Set(visible.map(\.id))
                        }
                    }
                    .font(.system(size: 14 * min(factor, 1.25), weight: .semibold))
                    .foregroundStyle(GCMDesign.accent)
                    .frame(minHeight: 44)

                    Spacer(minLength: 8)

                    Text("Đã chọn \(selectedIDs.count)")
                        .font(GCMDesign.sectionTitle(min(factor, 1.25)))
                        .lineLimit(1)

                    Spacer(minLength: 8)

                    Button("Xong") { endSelection() }
                        .font(.system(size: 15 * min(factor, 1.25), weight: .semibold))
                        .foregroundStyle(GCMDesign.accent)
                        .frame(minWidth: 52, minHeight: 44, alignment: .trailing)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 6)
            } else {
                HStack(spacing: 10) {
                    Image(systemName: "note.text")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(GCMDesign.accent)
                    Text("Ghi Chú Màu")
                        .font(GCMDesign.title(min(factor, 1.3)))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 4)
                    GCMIconAction(symbol: gridMode ? "list.bullet" : "square.grid.2x2",
                                  label: gridMode ? "Xem dạng danh sách" : "Xem dạng lưới") {
                        gridMode.toggle()
                    }
                    if !visible.isEmpty {
                        GCMIconAction(symbol: "checkmark.circle", label: "Chọn nhiều ghi chú") {
                            dismissKeyboard()
                            utilityPopup = nil
                            selecting = true
                        }
                    }
                    GCMIconAction(symbol: "ellipsis.circle", label: "Menu ghi chú") {
                        dismissKeyboard()
                        utilityPopup = utilityPopup == .more ? nil : .more
                    }
                    .homePopupAnchor(.more)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 6)
            }
        }
        .buttonStyle(QuietTapStyle())
    }

    // Floating frosted capsule bar at the bottom for multi-select actions.
    // Replaces both the old opaque bottom slab and the duplicated top icon bar.
    private var selectionBottomBar: some View {
        HStack(spacing: 4) {
            if scope == .trash {
                selectionButton("arrow.uturn.backward", title: "Khôi phục", anchor: .restore) {
                    executeBulkAction(.restore)
                }
                selectionButton("trash.slash", title: "Xóa hẳn", anchor: .erase, destructive: true) {
                    presentBulkPopup(.confirmErase, from: .erase)
                }
            } else {
                selectionButton("pin.fill", title: "Ghim", anchor: .pin) {
                    presentBulkPopup(.pin, from: .pin)
                }
                selectionButton("lock.fill", title: "Khóa", anchor: .lock) {
                    presentBulkPopup(.lock, from: .lock)
                }
                selectionButton("tag.fill", title: "Nhãn", anchor: .label) {
                    presentBulkPopup(.labels, from: .label)
                }
                selectionButton(
                    scope == .archived ? "tray.and.arrow.up" : "archivebox",
                    title: scope == .archived ? "Bỏ lưu" : "Lưu trữ",
                    anchor: .archive
                ) {
                    executeBulkAction(.archive(scope != .archived))
                }
                selectionButton("trash", title: "Xóa", anchor: .trash, destructive: true) {
                    presentBulkPopup(.confirmTrash, from: .trash)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.regularMaterial, in: Capsule())
        .overlay {
            Capsule().strokeBorder(Color.primary.opacity(0.10), lineWidth: 0.75)
        }
        .shadow(color: .black.opacity(0.14), radius: 14, y: 5)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .buttonStyle(QuietTapStyle())
    }

    private func selectionButton(_ symbol: String, title: String, anchor: HomePopupAnchor,
                                 destructive: Bool = false,
                                 action: @escaping () -> Void) -> some View {
        GCMSelectionAction(symbol: symbol, title: title,
                           destructive: destructive,
                           isEnabled: !selectedIDs.isEmpty, action: action)
            .homePopupAnchor(anchor)
    }

    private func utilityPopupCard(_ kind: UtilityPopup) -> some View {
        let width: CGFloat = kind == .more ? 236 : 216
        return NotesPopupPanel(width: width) {
            if kind == .create {
                GCMPopupRow(title: "Ghi chú mới", symbol: "square.and.pencil") {
                    utilityPopup = nil
                    create(.text)
                }
                GCMPopupRow(title: "Việc cần làm", symbol: "checklist", showDivider: false) {
                    utilityPopup = nil
                    create(.checklist)
                }
            } else if kind == .more {
                GCMPopupRow(title: "Thêm nhãn mới", symbol: "tag") {
                    utilityPopup = nil
                    showNewLabel = true
                }
                GCMPopupRow(title: "Đã ghim", symbol: "pin", selected: scope == .pinned) {
                    setScopeFromUtility(.pinned)
                }
                GCMPopupRow(title: "Lưu trữ", symbol: "archivebox", selected: scope == .archived) {
                    setScopeFromUtility(.archived)
                }
                GCMPopupRow(title: "Thùng rác", symbol: "trash", selected: scope == .trash, showDivider: false) {
                    setScopeFromUtility(.trash)
                }
            } else {
                GCMPopupRow(title: "Mới chỉnh sửa", symbol: "clock", selected: sortOrder == "modified") {
                    sortOrder = "modified"
                    utilityPopup = nil
                }
                GCMPopupRow(title: "Mới tạo", symbol: "calendar", selected: sortOrder == "created") {
                    sortOrder = "created"
                    utilityPopup = nil
                }
                GCMPopupRow(title: "Tên A–Z", symbol: "textformat.abc", selected: sortOrder == "title", showDivider: false) {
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

    private func presentBulkPopup(_ page: BulkPopupPage, from anchor: HomePopupAnchor) {
        guard selecting, !selectedIDs.isEmpty else { return }
        dismissKeyboard()
        if showBulkPopup && bulkPopupPage == page && activeBulkAnchor == anchor {
            showBulkPopup = false
            return
        }
        activeBulkAnchor = anchor
        bulkPopupPage = page
        showBulkPopup = true
    }

    private var bulkPopupWidth: CGFloat {
        switch bulkPopupPage {
        case .pin, .lock: return 212
        case .labels: return 238
        case .confirmTrash, .confirmErase: return 256
        }
    }

    private var bulkPopupHeaderTitle: String? {
        switch bulkPopupPage {
        case .labels: return "Chọn nhãn"
        case .confirmTrash: return "Chuyển vào thùng rác?"
        case .confirmErase: return "Xóa vĩnh viễn?"
        case .pin, .lock: return nil
        }
    }

    private var bulkPopupCard: some View {
        NotesPopupPanel(title: bulkPopupHeaderTitle, width: bulkPopupWidth) {
            if bulkPopupPage == .labels && store.labels.count > 5 {
                ScrollView {
                    VStack(spacing: 0) { bulkPopupRows }
                }
                .frame(height: 250)
            } else {
                VStack(spacing: 0) { bulkPopupRows }
            }
        }
    }

    @ViewBuilder private var bulkPopupRows: some View {
        switch bulkPopupPage {
        case .pin:
            GCMPopupRow(title: "Ghim lên đầu", symbol: "pin.fill") {
                executeBulkAction(.pin(true))
            }
            GCMPopupRow(title: "Bỏ ghim", symbol: "pin.slash", showDivider: false) {
                executeBulkAction(.pin(false))
            }
        case .lock:
            GCMPopupRow(title: "Khóa ghi chú", symbol: "lock.fill") {
                executeBulkAction(.lock(true))
            }
            GCMPopupRow(title: "Bỏ khóa", symbol: "lock.open", showDivider: false) {
                executeBulkAction(.lock(false))
            }
        case .labels:
            GCMPopupRow(title: "Không có nhãn", symbol: "tag.slash", showDivider: !store.labels.isEmpty) {
                executeBulkAction(.label(nil))
            }
            ForEach(Array(store.labels.enumerated()), id: \.element.id) { index, label in
                GCMPopupRow(
                    title: label.name,
                    symbol: "tag",
                    swatch: label.color.background,
                    showDivider: index < store.labels.count - 1
                ) {
                    executeBulkAction(.label(label.id))
                }
            }
        case .confirmTrash:
            Text("Ghi chú đã xóa có thể khôi phục từ Thùng rác.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
            GCMDesign.hairline.frame(height: 0.5)
            GCMPopupRow(title: "Xóa \(selectedIDs.count) ghi chú", symbol: "trash", destructive: true) {
                executeBulkAction(.trash)
            }
            GCMPopupRow(title: "Hủy", symbol: "xmark", showDivider: false) {
                showBulkPopup = false
            }
        case .confirmErase:
            Text("Thao tác này không thể hoàn tác.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
            GCMDesign.hairline.frame(height: 0.5)
            GCMPopupRow(title: "Xóa vĩnh viễn \(selectedIDs.count) mục", symbol: "trash.slash", destructive: true) {
                executeBulkAction(.erase)
            }
            GCMPopupRow(title: "Hủy", symbol: "xmark", showDivider: false) {
                showBulkPopup = false
            }
        }
    }

    private func estimatedUtilityHeight(_ kind: UtilityPopup) -> CGFloat {
        switch kind {
        case .create: return 94
        case .sort: return 140
        case .more: return 186
        }
    }

    private var estimatedBulkHeight: CGFloat {
        switch bulkPopupPage {
        case .pin, .lock: return 94
        case .labels: return 40 + min(CGFloat(store.labels.count + 1) * 46, 250)
        case .confirmTrash, .confirmErase: return 174
        }
    }

    @ViewBuilder
    private var utilityPopupOverlay: some View {
        if let utilityPopup, !selecting {
            GeometryReader { geometry in
                let fallback = CGSize(width: utilityPopup == .more ? 236 : 216,
                                      height: estimatedUtilityHeight(utilityPopup))
                let effectiveSize = utilityPopupSize.height > 10 ? utilityPopupSize : fallback
                ZStack {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { self.utilityPopup = nil }
                    utilityPopupCard(utilityPopup)
                        .background(
                            GeometryReader { cardProxy in
                                Color.clear.preference(key: PopupSizeKey.self, value: cardProxy.size)
                            }
                        )
                        .position(popupPosition(
                            size: effectiveSize,
                            anchor: popupAnchors[utilityPopup == .create ? .create : (utilityPopup == .more ? .more : .sort)],
                            in: geometry,
                            preferAbove: utilityPopup == .create
                        ))
                }
                .onPreferenceChange(PopupSizeKey.self) { newSize in
                    if newSize != .zero && newSize != utilityPopupSize {
                        utilityPopupSize = newSize
                    }
                }
                .onChange(of: utilityPopup) { _, _ in utilityPopupSize = .zero }
                .onDisappear { utilityPopupSize = .zero }
                .transaction { $0.disablesAnimations = true }
            }
        }
    }

    @ViewBuilder
    private var bulkPopupOverlay: some View {
        if selecting && showBulkPopup {
            GeometryReader { geometry in
                let fallback = CGSize(width: bulkPopupWidth, height: estimatedBulkHeight)
                let effectiveSize = bulkPopupSize.height > 10 ? bulkPopupSize : fallback
                ZStack {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { showBulkPopup = false }
                    bulkPopupCard
                        .background(
                            GeometryReader { cardProxy in
                                Color.clear.preference(key: PopupSizeKey.self, value: cardProxy.size)
                            }
                        )
                        .position(popupPosition(
                            size: effectiveSize,
                            anchor: popupAnchors[activeBulkAnchor],
                            in: geometry,
                            preferAbove: true
                        ))
                }
                .onPreferenceChange(PopupSizeKey.self) { newSize in
                    if newSize != .zero && newSize != bulkPopupSize {
                        bulkPopupSize = newSize
                    }
                }
                .onChange(of: bulkPopupPage) { _, _ in bulkPopupSize = .zero }
                .onDisappear { bulkPopupSize = .zero }
                .transaction { $0.disablesAnimations = true }
            }
        }
    }

    // Anchors and container are measured in the same global coordinate space.
    private func popupPosition(size: CGSize, anchor: CGRect?, in proxy: GeometryProxy,
                               preferAbove: Bool) -> CGPoint {
        let overlay = proxy.frame(in: .global)
        let fallback = CGRect(x: overlay.midX, y: overlay.midY, width: 0, height: 0)
        let target = anchor ?? fallback
        let gap: CGFloat = 10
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
            Text(selecting ? "Chạm vào thẻ để chọn hoặc bỏ chọn" : "\(visible.count) ghi chú")
                .font(.system(size: 13 * min(factor, 1.3), weight: .semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer()
            if !selecting {
                Button {
                    dismissKeyboard()
                    utilityPopup = utilityPopup == .sort ? nil : .sort
                } label: {
                    Label("Sắp xếp", systemImage: "arrow.up.arrow.down")
                        .font(.system(size: 13 * min(factor, 1.3), weight: .medium))
                        .foregroundStyle(GCMDesign.accent)
                        .frame(minHeight: 40)
                }
                .homePopupAnchor(.sort)
                .accessibilityLabel("Sắp xếp ghi chú")
            }
        }
        .frame(minHeight: 40)
        .padding(.horizontal, GCMDesign.pageInset)
        .padding(.top, 2)
        .padding(.bottom, 2)
        .buttonStyle(QuietTapStyle())
    }

    private var searchField: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Tìm ghi chú...", text: $query)
                .accessibilityLabel("Tìm ghi chú, hỗ trợ tiếng Việt không dấu")
                .font(.system(size: 15.5 * min(factor, 1.3)))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($searchFocused)
                .onSubmit { dismissKeyboard() }
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Xóa nội dung tìm kiếm")
            }
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 44)
        .background(GCMDesign.surface, in: RoundedRectangle(cornerRadius: GCMDesign.fieldRadius, style: .continuous))
        .padding(.horizontal, 15)
        .padding(.bottom, 8)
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
                        .font(.title3)
                        .foregroundStyle(GCMDesign.accent)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Thêm nhãn mới")
            }
            .padding(.leading, 15)
            .padding(.trailing, 20)
            .padding(.bottom, 8)
        }
        .buttonStyle(QuietTapStyle())
    }

    private func filterPill(_ title: String, for target: NoteScope, color: Color? = nil) -> some View {
        let selected = scope == target
        return GCMFilterChip(text: title, selected: selected,
                             fill: color ?? GCMDesign.surface,
                             pastel: color != nil, scale: factor) {
            dismissKeyboard()
            scope = target
        }
    }

    private var createButton: some View {
        Button {
            dismissKeyboard()
            utilityPopup = utilityPopup == .create ? nil : .create
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 25, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(GCMDesign.accent, in: Circle())
                .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
                .contentShape(Circle())
        }
        .buttonStyle(QuietTapStyle())
        .homePopupAnchor(.create)
        .accessibilityLabel("Tạo mới")
        .accessibilityHint("Chọn ghi chú hoặc việc cần làm")
        .padding(.bottom, 14)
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
        utilityPopup = nil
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
        bulkPopupPage = .pin
        utilityPopup = nil
    }

    // Perform a real data operation, then exit selection.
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
}

// MARK: - Non-dimming, sleek frosted popups

private enum BulkPopupPage: Equatable {
    case pin, lock, labels, confirmTrash, confirmErase
}

private enum BulkOperation {
    case pin(Bool)
    case lock(Bool)
    case label(UUID?)
    case archive(Bool)
    case trash, restore, erase
}

private struct QuietTapStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}

private enum UtilityPopup: Equatable {
    case more, sort, create
}

private enum HomePopupAnchor: Hashable {
    case more, sort, create, pin, lock, label, archive, trash, restore, erase
}

private struct HomePopupAnchorKey: PreferenceKey {
    static var defaultValue: [HomePopupAnchor: CGRect] = [:]

    static func reduce(value: inout [HomePopupAnchor: CGRect],
                       nextValue: () -> [HomePopupAnchor: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, newer in newer })
    }
}

private struct PopupSizeKey: PreferenceKey {
    static var defaultValue: CGSize = .zero

    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        let next = nextValue()
        if next != .zero { value = next }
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

// Lightweight frosted-glass popover menu: no dark backdrop, no bulky close bar.
private struct NotesPopupPanel<Content: View>: View {
    let title: String?
    let width: CGFloat
    let content: Content

    init(title: String? = nil, width: CGFloat, @ViewBuilder content: () -> Content) {
        self.title = title
        self.width = width
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            if let title {
                HStack {
                    Text(title)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 14)
                .frame(height: 38)
                GCMDesign.hairline.frame(height: 0.5)
            }
            content
        }
        .frame(width: width)
        .fixedSize(horizontal: false, vertical: true)
        .background(.regularMaterial,
                    in: RoundedRectangle(cornerRadius: GCMDesign.panelRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: GCMDesign.panelRadius, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.10), lineWidth: 0.75)
        )
        .shadow(color: .black.opacity(0.14), radius: 18, y: 8)
    }
}
