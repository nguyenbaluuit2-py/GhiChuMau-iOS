import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject private var store: NotesStore
    @AppStorage("appLockEnabled") private var appLockEnabled = false
    @AppStorage("notesGridMode") private var gridMode = true
    @AppStorage("uiTextScale") private var uiTextScale = 1.0
    @AppStorage("noteTextSize") private var noteTextSize = 17.0
    @AppStorage("noteFontChoice") private var noteFontChoice = NoteFontChoice.system.rawValue
    @State private var backupURL: URL?
    @State private var importing = false
    @State private var showRestoreWarning = false
    @State private var statusMessage: String?
    @State private var showingStatus = false
    @State private var labelToDelete: MemoLabel?
    @State private var showingNewLabel = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(isOn: $appLockEnabled) {
                        Label("Khóa ứng dụng", systemImage: "lock.shield")
                    }
                } header: {
                    Text("Quyền riêng tư")
                } footer: {
                    Text("Dùng Face ID hoặc mật mã iPhone. Khóa ghi chú chỉ hạn chế truy cập qua giao diện, không mã hóa riêng nội dung hay bản sao lưu JSON.")
                }

                Section {
                    Button {
                        do {
                            backupURL = try store.exportBackup()
                            statusMessage = "Đã tạo bản sao lưu. Chọn 'Chia sẻ bản sao lưu' để lưu vào Tệp hoặc gửi sang thiết bị khác."
                            showingStatus = true
                        } catch {
                            showError(error)
                        }
                    } label: {
                        Label("Tạo bản sao lưu JSON", systemImage: "square.and.arrow.up")
                    }
                    if let backupURL {
                        ShareLink(item: backupURL) {
                            Label("Chia sẻ bản sao lưu", systemImage: "square.and.arrow.up.on.square")
                        }
                    }
                    Button(role: .destructive) {
                        showRestoreWarning = true
                    } label: {
                        Label("Khôi phục từ bản sao lưu", systemImage: "arrow.clockwise.icloud")
                    }
                } header: {
                    Text("Sao lưu và khôi phục")
                } footer: {
                    Text("JSON gồm ghi chú, nhãn và ảnh, kể cả ghi chú đã khóa. Tệp không được mã hóa; hãy lưu ở nơi an toàn.")
                }

                Section {
                    Toggle(isOn: $gridMode) {
                        Label("Hiển thị ghi chú dạng lưới", systemImage: "square.grid.2x2")
                    }

                    Picker("Cỡ chữ giao diện", selection: $uiTextScale) {
                        Text("Nhỏ (100%)").tag(0.90)
                        Text("Vừa (115%)").tag(1.0)
                        Text("Lớn (135%)").tag(1.15)
                        Text("Rất lớn (155%)").tag(1.30)
                    }
                    .pickerStyle(.menu)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("Cỡ chữ nội dung ghi chú", systemImage: "textformat.size")
                            Spacer()
                            Text("\(Int(noteTextSize)) pt").foregroundStyle(.secondary)
                        }
                        Slider(value: $noteTextSize, in: 13...28, step: 1)
                    }

                    Picker("Phông chữ ghi chú", selection: $noteFontChoice) {
                        ForEach(NoteFontChoice.allCases) { face in
                            Text(face.title).tag(face.rawValue)
                        }
                    }
                    .pickerStyle(.menu)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Xem trước")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("Ghi chú tiếng Việt: Tôi yêu Hà Nội, Đà Nẵng và Huế.")
                            .font((NoteFontChoice(rawValue: noteFontChoice) ?? .system)
                                .font(size: CGFloat(noteTextSize) * min(GCMDesign.textScale(uiTextScale), 1.35)))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(GCMDesign.pageInset)
                    .background(GCMDesign.subduedSurface,
                                in: RoundedRectangle(cornerRadius: GCMDesign.fieldRadius, style: .continuous))
                    .padding(.vertical, 6)

                } header: {
                    Text("Giao diện và chữ viết")
                } footer: {
                    Text("Cỡ chữ giao diện áp dụng cho các mục. Cỡ chữ nội dung và phông chữ áp dụng cho ghi chú, checklist và thẻ xem trước.")
                }

                Section {
                    Button { showingNewLabel = true } label: {
                        Label("Thêm nhãn mới", systemImage: "plus.circle")
                    }
                    ForEach(store.labels) { label in
                        HStack(spacing: 10) {
                            Menu {
                                ForEach(NoteColor.allCases) { option in
                                    Button {
                                        store.updateLabelColor(label, color: option)
                                    } label: {
                                        Label(option.title, systemImage: label.color == option ? "checkmark" : "circle.fill")
                                    }
                                }
                            } label: {
                                Circle()
                                    .fill(label.color.background)
                                    .frame(width: 24, height: 24)
                                    .overlay(Circle().strokeBorder(Color.black.opacity(0.14), lineWidth: 1))
                                    .frame(width: 36, height: 36)
                                    .contentShape(Rectangle())
                            }
                            .accessibilityLabel("Đổi màu nhãn \(label.name)")

                            Text(label.name)
                            Spacer()
                            Button(role: .destructive) {
                                labelToDelete = label
                            } label: {
                                Image(systemName: "trash").foregroundStyle(.red)
                            }
                            .buttonStyle(.borderless)
                            .frame(width: GCMDesign.touchSize, height: GCMDesign.touchSize)
                            .accessibilityLabel("Xóa nhãn \(label.name)")
                        }
                    }
                } header: {
                    Text("Quản lý nhãn")
                } footer: {
                    Text("Chạm vào chấm màu bên trái để đổi màu cho nhãn.")
                }

                Section {
                    LabeledContent("Ghi chú", value: "\(store.notes.filter { $0.deletedAt == nil }.count)")
                    LabeledContent("Phiên bản", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Không xác định")
                } header: {
                    Text("Thông tin")
                } footer: {
                    Text("Ghi Chú Màu là ứng dụng độc lập, không liên kết với WeNote.")
                }
            }
            .font(.system(size: 16 * min(GCMDesign.textScale(uiTextScale), 1.3)))
            .tint(GCMDesign.accent)
            .scrollContentBackground(.hidden)
            .background(GCMDesign.canvas)
            .navigationTitle("Cài đặt")
            .sheet(isPresented: $showingNewLabel) {
                GCMNewLabelSheet { name, color in
                    store.addLabel(name, color: color)
                }
            }
            .alert("Thông báo", isPresented: $showingStatus) {
                Button("Đóng", role: .cancel) { }
            } message: { Text(statusMessage ?? "") }
            .confirmationDialog("Khôi phục sẽ thay thế tất cả ghi chú hiện tại", isPresented: $showRestoreWarning) {
                Button("Chọn tệp sao lưu", role: .destructive) { importing = true }
                Button("Hủy", role: .cancel) { }
            } message: { Text("Nên sao lưu dữ liệu hiện tại trước khi tiếp tục.") }
            .confirmationDialog("Xóa nhãn?", isPresented: Binding(
                get: { labelToDelete != nil },
                set: { if !$0 { labelToDelete = nil } }
            )) {
                Button("Xóa nhãn", role: .destructive) {
                    if let labelToDelete { store.deleteLabel(labelToDelete) }
                    labelToDelete = nil
                }
                Button("Hủy", role: .cancel) { labelToDelete = nil }
            } message: { Text("Các ghi chú vẫn được giữ lại và sẽ không còn nhãn này.") }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                do {
                    let fileURL = try result.get()
                    try store.importBackup(from: fileURL)
                    statusMessage = "Đã khôi phục dữ liệu thành công."
                    showingStatus = true
                } catch {
                    showError(error)
                }
            }
        }
    }

    private func showError(_ error: Error) {
        statusMessage = "Không thể hoàn tất: \(error.localizedDescription)"
        showingStatus = true
    }
}
