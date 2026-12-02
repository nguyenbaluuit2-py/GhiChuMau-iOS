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
    @State private var newLabelName = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Quyền riêng tư") {
                    Toggle(isOn: $appLockEnabled) {
                        Label("Khóa ứng dụng", systemImage: "lock.shield")
                    }
                    Text("Khóa toàn ứng dụng dùng Face ID, Touch ID hoặc mật mã iPhone. Từng ghi chú cũng có thể khóa riêng qua nút •••.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("Khóa ghi chú ngăn xem nội dung qua giao diện; không phải mã hóa riêng từng ghi chú. Tệp JSON sao lưu không được mã hóa.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Sao lưu và khôi phục") {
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
                    Text("Tệp sao lưu gồm ghi chú, nhãn và hình ảnh, kể cả nội dung ghi chú đã khóa. JSON không mã hóa, hãy lưu tại nơi an toàn.")
                        .font(.caption).foregroundStyle(.secondary)
                }

                Section("Giao diện và chữ viết") {
                    Toggle(isOn: $gridMode) {
                        Label("Hiển thị ghi chú dạng lưới", systemImage: "square.grid.2x2")
                    }

                    Picker("Cỡ chữ giao diện", selection: $uiTextScale) {
                        Text("Nhỏ").tag(0.90)
                        Text("Vừa").tag(1.0)
                        Text("Lớn").tag(1.15)
                        Text("Rất lớn").tag(1.30)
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
                                .font(size: CGFloat(noteTextSize * uiTextScale)))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(12)
                    .background(Color(uiColor: .tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                    .padding(.vertical, 6)

                    Text("Cỡ chữ giao diện áp dụng cho các mục trong Ghi Chú Màu; cỡ chữ ghi chú và phông chữ áp dụng cho nội dung, checklist và thẻ xem trước.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Quản lý nhãn") {
                    Button { showingNewLabel = true } label: {
                        Label("Thêm nhãn mới", systemImage: "plus.circle")
                    }
                    .alert("Thêm nhãn mới", isPresented: $showingNewLabel) {
                        TextField("Tên nhãn", text: $newLabelName)
                        Button("Hủy", role: .cancel) { newLabelName = "" }
                        Button("Thêm") {
                            store.addLabel(newLabelName)
                            newLabelName = ""
                        }
                    } message: {
                        Text("Nhãn mới sẽ xuất hiện ở trang ghi chú.")
                    }
                    ForEach(store.labels) { label in
                        HStack {
                            Circle().fill(label.color.background)
                                .frame(width: 20, height: 20)
                                .overlay(Circle().strokeBorder(.black.opacity(0.08)))
                            Text(label.name)
                            Spacer()
                            Button(role: .destructive) {
                                labelToDelete = label
                            } label: {
                                Image(systemName: "trash").foregroundStyle(.red)
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                }

                Section("Thông tin") {
                    LabeledContent("Ghi chú", value: "\(store.notes.filter { $0.deletedAt == nil }.count)")
                    LabeledContent("Phiên bản", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Không xác định")
                    Text("Ghi Chú Màu là ứng dụng độc lập lấy cảm hứng từ cách tổ chức ghi chú màu. Không liên kết với WeNote.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .font(.system(size: CGFloat(16 * uiTextScale)))
            .navigationTitle("Cài đặt")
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
