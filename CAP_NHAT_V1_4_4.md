# Cập nhật GhiChuMau v1.4.4

## Các chỉnh sửa theo yêu cầu

### 1) Vùng nhập ghi chú rộng hơn khi mở vào ghi chú
- `TextEditor` trong `NoteEditorView` đã được tăng chiều cao động theo màn hình.
- Vùng soạn nội dung giờ chiếm phần lớn khoảng trống còn lại thay vì chỉ một đoạn ngắn.
- Có thêm thao tác chạm vùng trống hoặc nút **Ẩn bàn phím** để thu bàn phím.

### 2) Popup thao tác gọn hơn và hiện sát nút vừa bấm
- Popup thao tác hàng loạt và popup tiện ích không còn chừa khoảng trắng dư khi số lượng mục ít.
- Popup được neo theo vị trí nút vừa bấm:
  - nút `...` trên thanh trên cùng,
  - nút `Sắp xếp`,
  - nút thao tác tròn phía dưới.
- Vị trí popup được tính lại để nằm gần nút bấm và tự tránh tràn mép màn hình.

### 3) Kiểm soát bàn phím tốt hơn
- Thêm nút **Ẩn bàn phím** trên thanh bàn phím.
- Thêm nút thu bàn phím ngay trong ô tìm kiếm khi ô tìm kiếm đang được focus.
- Khi mở ghi chú, đổi bộ lọc, mở popup, chọn nhiều, tạo ghi chú mới... hệ thống sẽ chủ động ẩn bàn phím để tránh hiện không đúng lúc.
- Kéo danh sách ghi chú có thể dismiss bàn phím.

## File đã chỉnh
- `GhiChuMau/NoteEditorView.swift`
- `GhiChuMau/NotesHomeView.swift`
