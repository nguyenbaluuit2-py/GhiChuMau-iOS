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
    @State private var isNewDraft: Bool
    @State private var needsReauthentication = false
    @State private var isReauthenticating = false
    @FocusState private var focusedField: EditorFocusField?
    @AppStorage("uiTextScale") private var uiTextScale = 1.0
    @AppStorage("noteTextSize") private var noteTextSize = 17.0
    @AppStorage("noteFontChoice") private var noteFontChoice = NoteFontChoice.system.rawValue

    private var factor: CGFloat { CGFloat(uiTextScale) }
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
                            .font(selectedFont.font(size: CGFloat(noteTextSize + 8) * factor, bold: true))
                            .textInputAutocapitalization(.sentences)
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

                        VStack(alignment: .leading, spacing: 6) {
                            Label("Tạo: \(NoteDateText.dateTime(draft.createdAt))", systemImage: "calendar.badge.plus")
                            Label("Lưu cuối: \(NoteDateText.dateTime(store.find(draft.id)?.modifiedAt ?? draft.modifiedAt))", systemImage: "clock.arrow.circlepath")
                            if isNewDraft && !draft.hasMeaningfulContent {
                                Label("Ghi chú trống sẽ không được lưu", systemImage: "info.circle")
                            } else {
                                Label("Tự động lưu khi chỉnh sửa", systemImage: "checkmark.circle")
                            }
                            if draft.isLocked {
                                Label("Đã khóa: sẽ yêu cầu Face ID hoặc mật mã khi mở lại", systemImage: "lock.fill")
                            }
                        }
                        .font(.system(size: 12 * factor))
                        .foregroundStyle(.black.opacity(0.53))
                    }
                    .padding(20)
                    .frame(minHeight: proxy.size.height - 6, alignment: .top)
                }
                .scrollDismissesKeyboard(.interactively)
                .background(draft.color.background.ignoresSafeArea())
            }
            .tint(.orange)
            .safeAreaInset(edge: .bottom) {
                editorTools
            }
            .navigationTitle(isInTrash ? "Thùng rác" :
                (draft.kind == .checklist ? "Chỉnh sửa danh sách" : "Chỉnh sửa ghi chú"))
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
                            Image(systemName: "ellipsis.circle")
                        }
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
        max(350, screenHeight - 325)
    }

    @ViewBuilder
    private func textEditorSection(totalHeight: CGFloat) -> some View {
        let targetHeight = editorAreaHeight(for: totalHeight)
        ZStack(alignment: .topLeading) {
            if draft.body.isEmpty {
                Text("Viết nội dung ghi chú...")
                    .font(selectedFont.font(size: CGFloat(noteTextSize) * factor))
                    .foregroundStyle(.black.opacity(0.38))
                    .padding(.top, 8)
                    .padding(.leading, 5)
                    .allowsHitTesting(false)
            }
            TextEditor(text: $draft.body)
                .font(selectedFont.font(size: CGFloat(noteTextSize) * factor))
                .scrollContentBackground(.hidden)
                .frame(minHeight: targetHeight, alignment: .top)
                .focused($focusedField, equals: .body)
                .disabled(isInTrash)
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
                        .font(.system(size: 14 * factor, weight: .medium))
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
                        .foregroundStyle(item.isDone ? .secondary : .primary)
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

    private var editorTools: some View {
        VStack(spacing: 9) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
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
                    Image(systemName: "textformat.size")
                        .font(.title3)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Cỡ chữ và phông chữ")
                if draft.reminderAt == nil {
                    Button {
                        draft.reminderAt = Date().addingTimeInterval(3600)
                    } label: {
                        Image(systemName: "alarm")
                            .font(.title3)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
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
                        Image(systemName: "alarm.fill")
                            .font(.title3)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Sửa nhắc nhở")
                }
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.title3)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Thêm ảnh")
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 7)
        }
        .padding(.top, 10)
        .background(.regularMaterial)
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
