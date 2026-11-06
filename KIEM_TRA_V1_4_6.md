# Kiểm tra Ghi Chú Màu v1.4.6

## Phạm vi thay đổi

- `GhiChuMau/NotesHomeView.swift`: định vị popup theo đúng nút bấm, giao diện popup thống nhất, chiều cao tự co.
- `GhiChuMau/NoteEditorView.swift`: khu vực nhập ghi chú thường và checklist cùng kích thước tối thiểu, tiêu đề phân biệt loại ghi chú.
- Các file `NotesStore.swift`, `Models.swift`, dữ liệu JSON và Bundle ID **không thay đổi**. Số phiên bản ứng dụng được đồng bộ thành 1.4.6 (build 9).

## Ma trận kiểm tra khi cài trên iPhone

| Nút hoặc hành động | Yêu cầu |
|---|---|
| Ghim trên thanh trên | Popup 2 mục **Ghim lên đầu / Bỏ ghim**, mở sát nút ghim, không nhảy xuống đáy màn hình |
| Khóa trên thanh trên | Popup 2 mục mở sát nút khóa |
| Nhãn trên thanh trên | Popup mở sát nút nhãn; danh sách dài mới cuộn |
| Xóa trên thanh trên | Popup xác nhận mở sát nút xóa |
| Xóa vĩnh viễn trong Thùng rác | Popup xác nhận neo sát nút tương ứng |
| Nút tròn `...` phía dưới | Popup tổng hợp mở phía trên nút tròn |
| Menu `...` trang chủ | Popup ở gần nút góc trên phải |
| Nút Sắp xếp | Popup ở gần nút Sắp xếp |
| Chỉ có 2 lựa chọn | Không có khoảng trắng thừa bên dưới |
| Chạm bên ngoài menu | Đóng popup, vẫn giữ lựa chọn nhiều |
| Ghi chú văn bản | Vùng nhập rộng, cùng lề, thanh màu và metadata với checklist |
| Checklist | Cùng kích thước vùng nhập, lề, thanh màu, ngày tạo/sửa với ghi chú |
| Mở rồi đóng ghi chú không sửa | Không đổi thời gian sửa |
| Đổi màu, sửa nội dung, tích checklist | Thời gian sửa chỉ đổi khi dữ liệu thực sự thay đổi |
| Nhấn giữ / bỏ chọn tất cả | Chế độ nhiều chọn hoạt động như trước |
| Cài đè v1.4.5 | Không thay đổi Bundle ID hoặc định dạng dữ liệu, có sao lưu JSON dự phòng |

## Kiểm tra tại môi trường hiện tại

Đã chạy `swiftc -parse` trên các file Swift: kiểm tra cú pháp qua. Đã so sánh nội dung mã nguồn lưu trữ/dữ liệu với v1.4.5, không có thay đổi. Xcode project chỉ đổi số phiên bản thành 1.4.6 (build 9). Chưa thể chạy `xcodebuild` hoặc kiểm thử iPhone thực tế trên môi trường Linux này, nên GitHub Actions là bước xác minh biên dịch cuối cùng.
