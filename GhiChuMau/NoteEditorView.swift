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
    @State private var measuredTextHeight: CGFloat = 0
    @State private var isNewDraft: Bool
    @State private var needsReauthentication = false
    @State private var isReauthenticating = false
    @FocusState private var focusedField: EditorFocusField?
    @AppStorage("uiTextScale") private var uiTextScale = 1.0
    @AppStorage("noteTextSize") private var noteTextSize = 17.0
    @AppStorage("noteFontChoice") private var noteFontChoice = NoteFontChoice.system.rawValue

    private var factor: CGFloat { GCMDesign.textScale(uiTextScale) }
    private var selectedFont: NoteFontChoice { NoteFontChoice(rawValue: noteFontChoice) ?? .system }

    init(note: MemoNote, isNew: Bool = false) {
        _draft = State(initialValue: note)
        _isNewDraft = State(initialValue: isNew)
    }

    private var isInTrash: Bool { draft.deletedAt != nil }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        TextField("Tiêu đề", text: $draft.title)
                            .font(selectedFont.font(size: min(CGFloat(noteTextSize) + 7, 32) * factor, bold: true))
                            .textInputAutocapitalization(.sentences)
                            .foregroundStyle(Color.black)
                            .disabled(isInTrash)
                            .focused($focusedField, equals: .title)

                        // Text and checklist share the same full-height editing region.
                        // Short lists no longer leave the metadata halfway up the page.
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
                            Label("Nhắc lúc \(date.formatted(date: .abbreviated, time: .shortened))", systemImage: "alarm")
                                .font(.subheadline)
                                .foregroundStyle(.black.opacity(0.65))
                        }

                        if isNewDraft && !draft.hasMeaningfulContent {
                            Label("Ghi chú trống sẽ không được lưu", systemImage: "info.circle")
                                .font(GCMDesign.supporting(factor))
                                .foregroundStyle(.black.opacity(0.53))
                        }
                        if draft.isLocked {
                            Label("Đã khóa: sẽ yêu cầu Face ID hoặc mật mã khi mở lại", systemImage: "lock.fill")
                                .font(GCMDesign.supporting(factor))
                                .foregroundStyle(.black.opacity(0.53))
                        }
                    }
                    .padding(GCMDesign.pageInset)
                    .frame(minHeight: proxy.size.height - 6, alignment: .top)
                }
                .scrollDismissesKeyboard(.interactively)
                .background(draft.color.background.ignoresSafeArea())
            }
            .tint(GCMDesign.accent)
            .safeAreaInset(edge: .bottom) {
                editorTools
            }
            .navigationTitle(isInTrash ? "Thùng rác" :
                (draft.kind == .checklist
                    ? (isNewDraft ? "Danh sách mới" : "Chỉnh sửa danh sách")
                    : (isNewDraft ? "Ghi chú mới" : "Chỉnh sửa ghi chú")))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if isInTrash {
                        Button("Khôi phục") {
                            skipSaveOnExit = true
                            store.restore(draft)
                            dismiss()
                        }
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
                                dismiss()
                            } label: {
                                Label(draft.isArchived ? "Bỏ lưu trữ" : "Lưu trữ", systemImage: "archivebox")
                            }
                            ShareLink(item: shareText) {
                                Label("Chia sẻ văn bản", systemImage: "square.and.arrow.up")
                            }
                            Divider()
                            Button(role: .destructive) {
                                skipSaveOnExit = true
                                store.moveToTrash(draft)
                                dismiss()
                            } label: {
                                Label("Chuyển vào thùng rác", systemImage: "trash")
                            }
                        } label: {
                            GCMToolbarSymbol(symbol: "ellipsis.circle")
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
                            dismiss()
                        }
                        .fontWeight(.semibold)
                    }
                }
            }
            .confirmationDialog("Xóa vĩnh viễn ghi chú?", isPresented: $showPermanentDelete) {
                Button("Xóa vĩnh viễn", role: .destructive) {
                    skipSaveOnExit = true
                    store.deleteForever(draft)
                    dismiss()
                }
            } message: {
                Text("Thao tác này không thể hoàn tác.")
            }
            .onChange(of: draft) { _, newValue in
                guard !skipSaveOnExit && !isInTrash else { return }
                if !isNewDraft || newValue.hasMeaningfulContent {
                    store.upsert(newValue)
                }
            }
            .onDisappear {
                guard !skipSaveOnExit && !isInTrash else { return }
                if isNewDraft && !draft.hasMeaningfulContent {
                    if let saved = store.find(draft.id) { store.deleteForever(saved) }
                } else {
                    store.upsert(draft)
                }
            }
            .onChange(of: selectedPhoto) { _, newPhoto in
                guard let newPhoto else { return }
                Task {
                    if let data = try? await newPhoto.loadTransferable(type: Data.self),
                       let filename = store.addPhoto(data) {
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
                if phase != .active && draft.isLocked {
                    needsReauthentication = true
                } else if phase == .active && needsReauthentication {
                    reauthenticate()
                }
            }
        }
    }

    private func editorAreaHeight(for screenHeight: CGFloat) -> CGFloat {
        max(350, screenHeight - 100)
    }

    // One scroll surface for long notes: the text view grows with its content,
    // leaving the outer ScrollView to manage scrolling and the keyboard.
    @ViewBuilder
    private func textEditorSection(totalHeight: CGFloat) -> some View {
        let font = selectedFont.font(size: CGFloat(noteTextSize) * factor)
        let targetHeight = editorAreaHeight(for: totalHeight)
        ZStack(alignment: .topLeading) {
            Text(draft.body.isEmpty ? " " : draft.body + "\n")
                .font(font)
                .foregroundStyle(.clear)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 8)
                .padding(.vertical, 12)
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
                    .foregroundStyle(.black.opacity(0.38))
                    .padding(.top, 8)
                    .padding(.leading, 5)
                    .allowsHitTesting(false)
            }
            TextEditor(text: $draft.body)
                .font(font)
                .foregroundColor(.black)
                .scrollContentBackground(.hidden)
                .scrollDisabled(true)
                .frame(height: max(targetHeight, measuredTextHeight + 30), alignment: .top)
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
        VStack(alignment: .leading, spacing: 13) {
            let filled = draft.items.filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            let done = filled.filter(\.isDone).count
            if !filled.isEmpty {
                HStack {
                    Label("Đã xong \(done)/\(filled.count)", systemImage: "checklist")
                        .font(GCMDesign.control(factor))
                        .foregroundStyle(.black.opacity(0.55))
                    Spacer()
                    if done > 0 && !isInTrash {
                        Button("Xóa mục đã xong") {
                            draft.items.removeAll { $0.isDone }
                        }
                        .font(.caption)
                    }
                }
                .padding(.bottom, 3)
            }
            ForEach($draft.items) { $item in
                HStack(alignment: .center, spacing: 10) {
                    Button { item.isDone.toggle() } label: {
                        Image(systemName: item.isDone ? "checkmark.square.fill" : "square")
                            .font(.title2)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.isDone ? "Đánh dấu chưa xong: \(item.text)" : "Đánh dấu hoàn thành: \(item.text)")
                    TextField("Việc cần làm", text: $item.text, axis: .vertical)
                        .font(selectedFont.font(size: CGFloat(noteTextSize) * factor))
                        .strikethrough(item.isDone)
                        .foregroundStyle(item.isDone ? Color.black.opacity(0.52) : Color.black)
                    Button {
                        draft.items.removeAll { $0.id == item.id }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Xóa mục: \(item.text)")
                }
            }
            Button {
                draft.items.append(ChecklistItem())
            } label: {
                Label("Thêm mục", systemImage: "plus.circle.fill")
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .padding(.top, 4)
            .font(GCMDesign.control(factor))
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
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        if !isInTrash {
                            Button {
                                draft.photoNames.removeAll { $0 == name }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(.white)
                                    .shadow(radius: 2)
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .accessibilityLabel("Gỡ ảnh khỏi ghi chú")
                            .padding(6)
                        }
                    }
                }
            }
        }
    }

    private var editorDates: some View {
        let saved = store.find(draft.id) ?? draft
        return VStack(alignment: .leading, spacing: 3) {
            Label("Tạo: \(NoteDateText.dateTime(saved.createdAt))", systemImage: "calendar.badge.plus")
            Label("Sửa: \(NoteDateText.dateTime(saved.modifiedAt))", systemImage: "clock.arrow.circlepath")
        }
        .font(GCMDesign.supporting(factor))
        .monospacedDigit()
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
        .accessibilityElement(children: .combine)
    }

    private var editorTools: some View {
        VStack(spacing: 6) {
            editorDates
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(NoteColor.allCases) { color in
                        Button { draft.color = color } label: {
                            Circle()
                                .fill(color.background)
                                .frame(width: 32, height: 32)
                                .overlay(Circle().strokeBorder(.black.opacity(0.13)))
                                .overlay {
                                    if draft.color == color {
                                        Image(systemName: "checkmark")
                                            .font(.caption.bold())
                                            .foregroundStyle(.black)
                                    }
                                }
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .accessibilityLabel("Màu \(color.title)")
                        .accessibilityAddTraits(draft.color == color ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 16)
            }
            HStack(spacing: 8) {
                Menu {
                    Button("Không có nhãn") { draft.labelID = nil }
                    ForEach(store.labels) { label in
                        Button(label.name) { draft.labelID = label.id }
                    }
                } label: {
                    Label(labelTitle, systemImage: "tag")
                        .font(.system(size: 16 * factor))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Nhãn: \(labelTitle)")
                Spacer(minLength: 0)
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
                    GCMToolbarSymbol(symbol: "textformat.size")
                }
                .accessibilityLabel("Cỡ chữ và phông chữ")
                if draft.reminderAt == nil {
                    Button {
                        draft.reminderAt = Date().addingTimeInterval(3600)
                    } label: {
                        GCMToolbarSymbol(symbol: "alarm")
                    }
                    .accessibilityLabel("Thêm nhắc nhở")
                } else {
                    Menu {
                        DatePicker("Thời gian", selection: Binding(
                            get: { draft.reminderAt ?? Date().addingTimeInterval(3600) },
                            set: { draft.reminderAt = $0 }
                        ), in: Date()..., displayedComponents: [.date, .hourAndMinute])
                        Button("Bỏ nhắc nhở", role: .destructive) { draft.reminderAt = nil }
                    } label: {
                        GCMToolbarSymbol(symbol: "alarm.fill")
                    }
                    .accessibilityLabel("Sửa nhắc nhở")
                }
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    GCMToolbarSymbol(symbol: "photo.on.rectangle")
                }
                .accessibilityLabel("Thêm ảnh")
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 7)
        }
        .padding(.top, 10)
        .background(GCMDesign.surface)
        .overlay(alignment: .top) { GCMDesign.hairline.frame(height: 1) }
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
}

private struct EditorTextHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
