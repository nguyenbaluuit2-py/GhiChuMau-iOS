import SwiftUI
import PhotosUI
import UIKit

struct NoteEditorView: View {
    @EnvironmentObject private var store: NotesStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @State private var draft: MemoNote
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var skipSaveOnExit = false
    @State private var showPermanentDelete = false
    @State private var showColorPalette = false
    @State private var showReminderSheet = false
    @State private var previewPhotoItem: PhotoPreviewItem?
    @State private var measuredTextHeight: CGFloat = 0
    @State private var isNewDraft: Bool
    @State private var needsReauthentication = false
    @State private var isReauthenticating = false
    @State private var saveTask: Task<Void, Never>?
    @State private var addedPhotosInSession: [String] = []
    @FocusState private var focusedField: EditorFocusField?
    @AppStorage("uiTextScale") private var uiTextScale = 1.0
    @AppStorage("noteTextSize") private var noteTextSize = 17.0
    @AppStorage("noteFontChoice") private var noteFontChoice = NoteFontChoice.system.rawValue

    private var factor: CGFloat { GCMDesign.textScale(uiTextScale) }
    private var selectedFont: NoteFontChoice { NoteFontChoice(rawValue: noteFontChoice) ?? .system }
    // Rich warm orange that stays crisp on all 7 pastel backgrounds (including yellow & peach).
    private var paperAccent: Color { Color(red: 0.82, green: 0.38, blue: 0.02) }

    init(note: MemoNote, isNew: Bool = false) {
        _draft = State(initialValue: note)
        _isNewDraft = State(initialValue: isNew)
    }

    private var isInTrash: Bool { draft.deletedAt != nil }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        TextField(
                            "",
                            text: $draft.title,
                            prompt: Text("Tiêu đề").foregroundStyle(Color.black.opacity(0.36)),
                            axis: .vertical
                        )
                        .font(selectedFont.font(size: min(CGFloat(noteTextSize) + 6, 30) * min(factor, 1.35), bold: true))
                        .textInputAutocapitalization(.sentences)
                        .foregroundStyle(Color.black.opacity(0.90))
                        .disabled(isInTrash)
                        .focused($focusedField, equals: .title)

                        // Text and checklist share the same full-height editing region.
                        if draft.kind == .text {
                            textEditorSection(totalHeight: proxy.size.height)
                        } else {
                            checklistEditor
                                .frame(minHeight: editorAreaHeight(for: proxy.size.height), alignment: .top)
                        }

                        if !draft.photoNames.isEmpty {
                            photosGrid
                        }

                        if let date = draft.reminderAt {
                            Button {
                                if !isInTrash { showReminderSheet = true }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "alarm.fill")
                                        .font(.system(size: 13, weight: .semibold))
                                    Text("Nhắc lúc \(NoteDateText.dateTime(date))")
                                        .font(.system(size: 13.5 * min(factor, 1.3), weight: .medium))
                                    if !isInTrash {
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 11, weight: .semibold))
                                            .opacity(0.6)
                                    }
                                }
                                .foregroundStyle(Color.black.opacity(0.74))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.black.opacity(0.07), in: Capsule())
                            }
                            .buttonStyle(.plain)
                            .disabled(isInTrash)
                        }

                        if isNewDraft && !draft.hasMeaningfulContent {
                            Label("Ghi chú trống sẽ không được lưu", systemImage: "info.circle")
                                .font(GCMDesign.supporting(min(factor, 1.3)))
                                .foregroundStyle(Color.black.opacity(0.50))
                        }
                        if draft.isLocked {
                            Label("Đã khóa: sẽ yêu cầu Face ID hoặc mật mã khi mở lại", systemImage: "lock.fill")
                                .font(GCMDesign.supporting(min(factor, 1.3)))
                                .foregroundStyle(Color.black.opacity(0.54))
                        }

                        editorDatesFooter
                            .padding(.top, 8)
                    }
                    .padding(.horizontal, GCMDesign.pageInset)
                    .padding(.top, 12)
                    .padding(.bottom, 20)
                    .frame(minHeight: proxy.size.height - 6, alignment: .top)
                }
                .scrollDismissesKeyboard(.interactively)
                .background(draft.color.background.ignoresSafeArea())
            }
            .tint(paperAccent)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                editorTools
            }
            .navigationTitle(isInTrash ? "Thùng rác" :
                (draft.kind == .checklist
                    ? (isNewDraft ? "Danh sách mới" : "Việc cần làm")
                    : (isNewDraft ? "Ghi chú mới" : "Ghi chú")))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(draft.color.background, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if isInTrash {
                        Button("Khôi phục") {
                            saveTask?.cancel()
                            skipSaveOnExit = true
                            store.restore(draft)
                            dismiss()
                        }
                        .foregroundStyle(paperAccent)
                    } else {
                        Menu {
                            Button {
                                draft.isPinned.toggle()
                            } label: {
                                Label(draft.isPinned ? "Bỏ ghim" : "Ghim ghi chú", systemImage: "pin")
                            }
                            Button {
                                draft.isLocked.toggle()
                            } label: {
                                Label(draft.isLocked ? "Bỏ khóa ghi chú" : "Khóa ghi chú", systemImage: draft.isLocked ? "lock.open" : "lock")
                            }
                            Button {
                                draft.isArchived.toggle()
                                commitDraftNow()
                                dismiss()
                            } label: {
                                Label(draft.isArchived ? "Bỏ lưu trữ" : "Lưu trữ", systemImage: "archivebox")
                            }
                            ShareLink(item: shareText) {
                                Label("Chia sẻ văn bản", systemImage: "square.and.arrow.up")
                            }
                            Divider()
                            Button(role: .destructive) {
                                saveTask?.cancel()
                                skipSaveOnExit = true
                                store.moveToTrash(draft)
                                dismiss()
                            } label: {
                                Label("Chuyển vào thùng rác", systemImage: "trash")
                            }
                        } label: {
                            GCMToolbarSymbol(symbol: "ellipsis.circle", tint: paperAccent)
                        }
                        .accessibilityLabel("Tùy chọn ghi chú")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if isInTrash {
                        Button("Xóa hẳn", role: .destructive) { showPermanentDelete = true }
                    } else {
                        Button("Xong") {
                            dismissKeyboard()
                            commitDraftNow()
                            dismiss()
                        }
                        .fontWeight(.semibold)
                        .foregroundStyle(paperAccent)
                    }
                }
            }
            .confirmationDialog("Xóa vĩnh viễn ghi chú?", isPresented: $showPermanentDelete) {
                Button("Xóa vĩnh viễn", role: .destructive) {
                    saveTask?.cancel()
                    skipSaveOnExit = true
                    store.deleteForever(draft)
                    dismiss()
                }
            } message: {
                Text("Thao tác này không thể hoàn tác.")
            }
            .sheet(isPresented: $showReminderSheet) {
                ReminderPickerSheet(
                    initialDate: draft.reminderAt,
                    onSave: { date in draft.reminderAt = date },
                    onRemove: { draft.reminderAt = nil }
                )
            }
            .sheet(item: $previewPhotoItem) { item in
                if let image = store.image(for: item.id) {
                    PhotoPreviewSheet(image: image)
                }
            }
            .onChange(of: draft) { _, newValue in
                guard !skipSaveOnExit && !isInTrash else { return }
                scheduleDebouncedSave(for: newValue)
            }
            .onDisappear {
                saveTask?.cancel()
                guard !skipSaveOnExit && !isInTrash else { return }
                commitDraftNow()
                if isNewDraft && !draft.hasMeaningfulContent {
                    store.cleanupUnusedPhotos(addedPhotosInSession)
                }
            }
            .onChange(of: selectedPhoto) { _, newPhoto in
                guard let newPhoto else { return }
                Task {
                    if let data = try? await newPhoto.loadTransferable(type: Data.self),
                       let filename = store.addPhoto(data) {
                        addedPhotosInSession.append(filename)
                        draft.photoNames.append(filename)
                    }
                    selectedPhoto = nil
                }
            }
            .overlay {
                if needsReauthentication {
                    VStack(spacing: 18) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(.orange)
                        Text("Ghi chú đã khóa")
                            .font(.title2.bold())
                        Text("Xác thực để tiếp tục xem nội dung")
                            .foregroundStyle(.secondary)
                        Button("Mở bằng Face ID / mật mã") { reauthenticate() }
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                            .disabled(isReauthenticating)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(uiColor: .systemBackground).ignoresSafeArea())
                }
            }
            .onAppear {
                focusedField = nil
            }
            .onChange(of: scenePhase) { _, phase in
                if phase != .active {
                    saveTask?.cancel()
                    if !skipSaveOnExit && !isInTrash {
                        commitDraftNow()
                    }
                    if draft.isLocked {
                        needsReauthentication = true
                    }
                } else if phase == .active && needsReauthentication {
                    reauthenticate()
                }
            }
        }
    }

    @MainActor
    private func scheduleDebouncedSave(for snapshot: MemoNote) {
        saveTask?.cancel()
        saveTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            guard !Task.isCancelled else { return }
            if !isNewDraft || snapshot.hasMeaningfulContent {
                store.upsert(snapshot)
            }
        }
    }

    @MainActor
    private func commitDraftNow() {
        if isNewDraft && !draft.hasMeaningfulContent {
            if let saved = store.find(draft.id) {
                store.deleteForever(saved)
            }
        } else {
            store.upsert(draft)
        }
    }

    private func editorAreaHeight(for screenHeight: CGFloat) -> CGFloat {
        max(340, screenHeight - 130)
    }

    // One scroll surface for long notes: the text view grows with its content,
    // leaving the outer ScrollView to manage scrolling and the keyboard.
    @ViewBuilder
    private func textEditorSection(totalHeight: CGFloat) -> some View {
        let font = selectedFont.font(size: CGFloat(noteTextSize) * min(factor, 1.35))
        let targetHeight = editorAreaHeight(for: totalHeight)
        ZStack(alignment: .topLeading) {
            Text(draft.body.isEmpty ? " " : draft.body + "\n")
                .font(font)
                .foregroundStyle(.clear)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 10)
                .background(
                    GeometryReader { geometry in
                        Color.clear.preference(key: EditorTextHeightKey.self, value: geometry.size.height)
                    }
                )
                .hidden()
                .allowsHitTesting(false)

            if draft.body.isEmpty {
                Text("Viết nội dung ghi chú...")
                    .font(font)
                    .foregroundStyle(Color.black.opacity(0.36))
                    .padding(.top, 8)
                    .allowsHitTesting(false)
            }
            TextEditor(text: $draft.body)
                .font(font)
                .foregroundStyle(Color.black)
                .scrollContentBackground(.hidden)
                .scrollDisabled(true)
                .padding(.horizontal, -5)
                .frame(height: max(targetHeight, measuredTextHeight + 36), alignment: .top)
                .focused($focusedField, equals: .body)
                .disabled(isInTrash)
        }
        .onPreferenceChange(EditorTextHeightKey.self) { height in
            if abs(height - measuredTextHeight) > 1 { measuredTextHeight = height }
        }
        .contentShape(Rectangle())
    }

    private func dismissKeyboard() {
        focusedField = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func reauthenticate() {
        guard !isReauthenticating else { return }
        isReauthenticating = true
        NoteAccess.authenticate(reason: "Mở lại ghi chú riêng tư") { success in
            isReauthenticating = false
            if success { needsReauthentication = false }
        }
    }

    private var shareText: String {
        if draft.kind == .text { return draft.title + "\n\n" + draft.body }
        return draft.title + "\n\n" + draft.items.map {
            ($0.isDone ? "[x] " : "[ ] ") + $0.text
        }.joined(separator: "\n")
    }

    private var checklistEditor: some View {
        VStack(alignment: .leading, spacing: 10) {
            let filled = draft.items.filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            let done = filled.filter(\.isDone).count
            if !filled.isEmpty {
                HStack {
                    Label("Đã xong \(done)/\(filled.count)", systemImage: "checklist")
                        .font(.system(size: 13.5 * min(factor, 1.3), weight: .semibold))
                        .foregroundStyle(Color.black.opacity(0.58))
                    Spacer()
                    if done > 0 && !isInTrash {
                        Button("Xóa mục đã xong") {
                            draft.items.removeAll { $0.isDone }
                        }
                        .font(.system(size: 13 * min(factor, 1.25), weight: .semibold))
                        .foregroundStyle(paperAccent)
                        .frame(minHeight: 40)
                    }
                }
            }
            ForEach($draft.items) { $item in
                HStack(alignment: .center, spacing: 6) {
                    Button { item.isDone.toggle() } label: {
                        Image(systemName: item.isDone ? "checkmark.square.fill" : "square")
                            .font(.system(size: 21, weight: .medium))
                            .foregroundStyle(item.isDone ? paperAccent : Color.black.opacity(0.58))
                            .frame(width: 40, height: 40)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.isDone ? "Đánh dấu chưa xong: \(item.text)" : "Đánh dấu hoàn thành: \(item.text)")

                    TextField(
                        "",
                        text: $item.text,
                        prompt: Text("Việc cần làm").foregroundStyle(Color.black.opacity(0.36)),
                        axis: .vertical
                    )
                    .font(selectedFont.font(size: CGFloat(noteTextSize) * min(factor, 1.35)))
                    .strikethrough(item.isDone)
                    .foregroundStyle(item.isDone ? Color.black.opacity(0.48) : Color.black.opacity(0.88))
                    .focused($focusedField, equals: .checklistItem(item.id))

                    Button {
                        let idToRemove = item.id
                        draft.items.removeAll { $0.id == idToRemove }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 17))
                            .foregroundStyle(Color.black.opacity(0.32))
                            .frame(width: 40, height: 40)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Xóa mục: \(item.text)")
                }
            }
            Button {
                let newItem = ChecklistItem()
                draft.items.append(newItem)
                focusedField = .checklistItem(newItem.id)
            } label: {
                Label("Thêm mục", systemImage: "plus.circle.fill")
                    .font(.system(size: 15 * min(factor, 1.3), weight: .semibold))
                    .foregroundStyle(paperAccent)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 2)
        }
        .disabled(isInTrash)
    }

    private var photosGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            ForEach(draft.photoNames, id: \.self) { name in
                if let image = store.image(for: name) {
                    ZStack(alignment: .topTrailing) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 145)
                            .frame(maxWidth: .infinity)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .onTapGesture {
                                dismissKeyboard()
                                previewPhotoItem = PhotoPreviewItem(id: name)
                            }
                        if !isInTrash {
                            Button {
                                draft.photoNames.removeAll { $0 == name }
                                store.cleanupUnusedPhotos([name])
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(.white)
                                    .shadow(radius: 2)
                                    .frame(width: 40, height: 40)
                                    .contentShape(Rectangle())
                            }
                            .accessibilityLabel("Gỡ ảnh khỏi ghi chú")
                            .padding(4)
                        }
                    }
                }
            }
        }
    }

    private var editorDatesFooter: some View {
        let saved = store.find(draft.id) ?? draft
        return VStack(alignment: .leading, spacing: 4) {
            Label("Tạo: \(NoteDateText.dateTime(saved.createdAt))", systemImage: "calendar.badge.plus")
            Label("Sửa: \(NoteDateText.dateTime(saved.modifiedAt))", systemImage: "clock.arrow.circlepath")
        }
        .font(.system(size: 12 * min(factor, 1.25)))
        .monospacedDigit()
        .foregroundStyle(Color.black.opacity(0.46))
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // Compact pastel-matched single-row toolbar with an optional inline color palette strip.
    // Replaces the tall opaque white block at the bottom of the editor.
    private var editorTools: some View {
        VStack(spacing: 8) {
            if showColorPalette && !isInTrash {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(NoteColor.allCases) { color in
                            Button {
                                draft.color = color
                            } label: {
                                Circle()
                                    .fill(color.background)
                                    .frame(width: 32, height: 32)
                                    .overlay(Circle().strokeBorder(Color.black.opacity(0.18), lineWidth: 1))
                                    .overlay {
                                        if draft.color == color {
                                            Image(systemName: "checkmark")
                                                .font(.caption.bold())
                                                .foregroundStyle(.black)
                                        }
                                    }
                                    .frame(width: 40, height: 40)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Màu \(color.title)")
                            .accessibilityAddTraits(draft.color == color ? .isSelected : [])
                        }
                    }
                    .padding(.horizontal, 12)
                }
                .padding(.vertical, 4)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().strokeBorder(Color.black.opacity(0.08), lineWidth: 0.75))
                .shadow(color: .black.opacity(0.10), radius: 10, y: 3)
                .padding(.horizontal, 14)
            }

            HStack(spacing: 6) {
                Button {
                    showColorPalette.toggle()
                } label: {
                    Circle()
                        .fill(draft.color.background)
                        .frame(width: 24, height: 24)
                        .overlay(
                            Circle().strokeBorder(
                                showColorPalette ? paperAccent : Color.black.opacity(0.28),
                                lineWidth: showColorPalette ? 2.2 : 1.2
                            )
                        )
                        .frame(width: 42, height: 42)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Đổi màu giấy ghi chú")

                Menu {
                    Button("Không có nhãn") { draft.labelID = nil }
                    ForEach(store.labels) { label in
                        Button(label.name) { draft.labelID = label.id }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "tag")
                            .font(.system(size: 13, weight: .semibold))
                        Text(labelTitle)
                            .font(.system(size: 13.5 * min(factor, 1.2), weight: .medium))
                            .lineLimit(1)
                    }
                    .foregroundStyle(Color.black.opacity(0.76))
                    .padding(.horizontal, 11)
                    .frame(height: 34)
                    .background(Color.black.opacity(0.07), in: Capsule())
                }
                .accessibilityLabel("Nhãn: \(labelTitle)")

                Spacer(minLength: 4)

                Menu {
                    Section("Cỡ chữ (áp dụng mọi ghi chú)") {
                        Button("Chữ nhỏ hơn") { noteTextSize = max(13, noteTextSize - 1) }
                        Button("Chữ lớn hơn") { noteTextSize = min(28, noteTextSize + 1) }
                        Button("Cỡ mặc định 17 pt") { noteTextSize = 17 }
                    }
                    Section("Phông chữ") {
                        ForEach(NoteFontChoice.allCases) { face in
                            Button {
                                noteFontChoice = face.rawValue
                            } label: {
                                Label(face.title, systemImage: noteFontChoice == face.rawValue ? "checkmark" : "textformat")
                            }
                        }
                    }
                } label: {
                    GCMToolbarSymbol(symbol: "textformat.size", tint: paperAccent)
                }
                .accessibilityLabel("Cỡ chữ và phông chữ")

                Button {
                    dismissKeyboard()
                    showReminderSheet = true
                } label: {
                    GCMToolbarSymbol(symbol: draft.reminderAt == nil ? "alarm" : "alarm.fill", tint: paperAccent)
                }
                .accessibilityLabel(draft.reminderAt == nil ? "Thêm nhắc nhở" : "Sửa nhắc nhở")

                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    GCMToolbarSymbol(symbol: "photo.on.rectangle", tint: paperAccent)
                }
                .accessibilityLabel("Thêm ảnh")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(draft.color.background.opacity(0.95))
            .overlay(alignment: .top) {
                Color.black.opacity(0.08).frame(height: 0.75)
            }
        }
        .disabled(isInTrash)
    }

    private var labelTitle: String {
        guard let id = draft.labelID else { return "Nhãn" }
        return store.labels.first(where: { $0.id == id })?.name ?? "Nhãn"
    }
}

private enum EditorFocusField: Hashable {
    case title
    case body
    case checklistItem(UUID)
}

private struct EditorTextHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

// Native graphical date & time picker sheet (replaces broken DatePicker-in-Menu).
private struct ReminderPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var chosenDate: Date
    let hasExisting: Bool
    let onSave: (Date) -> Void
    let onRemove: () -> Void

    init(initialDate: Date?, onSave: @escaping (Date) -> Void, onRemove: @escaping () -> Void) {
        let defaultDate = max(initialDate ?? Date().addingTimeInterval(3600), Date().addingTimeInterval(60))
        _chosenDate = State(initialValue: defaultDate)
        self.hasExisting = initialDate != nil
        self.onSave = onSave
        self.onRemove = onRemove
    }

    private var tomorrowMorning: Date {
        let cal = Calendar.current
        let nextDay = cal.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        return cal.date(bySettingHour: 8, minute: 0, second: 0, of: nextDay) ?? nextDay
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 8) {
                        quickChip("+1 giờ") {
                            chosenDate = Date().addingTimeInterval(3600)
                        }
                        quickChip("+3 giờ") {
                            chosenDate = Date().addingTimeInterval(3 * 3600)
                        }
                        quickChip("Sáng mai 08:00") {
                            chosenDate = tomorrowMorning
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    DatePicker(
                        "Thời gian nhắc",
                        selection: $chosenDate,
                        in: Date()...,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .datePickerStyle(.graphical)
                    .environment(\.locale, Locale(identifier: "vi_VN"))
                    .padding(.horizontal, 12)

                    if hasExisting {
                        Button(role: .destructive) {
                            onRemove()
                            dismiss()
                        } label: {
                            Label("Bỏ nhắc nhở", systemImage: "bell.slash")
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(.bordered)
                        .tint(.red)
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("Đặt nhắc nhở")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Lưu") {
                        onSave(chosenDate)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .tint(GCMDesign.accent)
    }

    private func quickChip(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 36)
                .background(GCMDesign.accent.opacity(0.12), in: Capsule())
                .foregroundStyle(GCMDesign.accent)
        }
        .buttonStyle(.plain)
    }
}

private struct PhotoPreviewItem: Identifiable {
    let id: String
}

private struct PhotoPreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    let image: UIImage

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .padding(8)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Đóng") { dismiss() }
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }
}
