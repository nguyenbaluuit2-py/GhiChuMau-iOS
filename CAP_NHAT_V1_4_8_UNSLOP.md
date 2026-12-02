# Ghi Chú Màu v1.4.8 — Unslop Anything, vòng cải thiện tiếp theo

## Hướng thiết kế (giữ bản sắc)
1. **Sản phẩm:** ghi chú, checklist và tìm kiếm nhanh trên iPhone.
2. **Sử dụng:** thao tác một tay, đọc và sửa nội dung dài, kiểm soát bàn phím tự nhiên.
3. **Tính cách:** rõ ràng, ấm áp, trực tiếp — không trang trí thừa.
4. **Điểm nhấn:** nền pastel của ghi chú và màu cam cho hành động.
5. **Dấu hiệu đặc trưng:** hai nút tạo riêng và chọn nhiều bằng nhấn giữ được giữ nguyên.

## Thay đổi thực tế
- `GhiChuMau/NoteEditorView.swift`: ghi chú văn bản dài dùng một mặt cuộn chung; TextEditor tự tăng chiều cao theo nội dung, tránh cuộn lồng nhau. Tiêu đề phân biệt ghi chú mới/danh sách mới với chỉnh sửa. Giữ thao tác bàn phím tự nhiên, **không thêm nút thu bàn phím**.
- `GhiChuMau/NotesHomeView.swift`: thông báo danh sách rỗng khớp với từng mục (Tất cả, Đã ghim, Lưu trữ, Thùng rác, nhãn); không gợi ý tạo ghi chú trong Thùng rác. Khi chọn tất cả, không hiển thị lặp nút Bỏ chọn ở cả trên/dưới. Tăng vùng chạm cho ô xóa tìm kiếm, nhãn, nút Thêm nhãn, Xong, đóng chọn nhiều và nút Sắp xếp. Nhấn Search để thu bàn phím, không thêm nút riêng.
- `GhiChuMau/NoteCardView.swift`: ngày tạo/sửa rõ hơn và chữ số đồng đều; không ẩn ngày giờ.
- `GhiChuMau/NotesCalendarView.swift`: mũi tên chuyển tháng và nút Hôm nay tối thiểu 44pt; thêm nhãn trợ năng và trạng thái cho từng ngày; tiêu đề tháng không tràn ở cỡ chữ lớn.
- `GhiChuMau/Models.swift`: tái sử dụng bộ định dạng ngày giờ trong các thẻ, giữ nguyên format `dd/MM/yyyy HH:mm`, giảm cấp phát formatter lặp lại khi cuộn.
- `GhiChuMau.xcodeproj/project.pbxproj`: số phiên bản 1.4.8, build 11.

## Điều giữ nguyên
- Menu popup có neo vị trí, không phủ tối ở trang chủ.
- Cả thanh công cụ chọn nhiều phía trên và nút tròn nổi phía dưới.
- Màu cam, thẻ pastel, hai nút tạo ghi chú và checklist.
- `NotesStore.swift`, dữ liệu ghi chú và quy tắc sửa/ngày tạo.
- Bundle ID `com.ghichumau.notes`, định dạng JSON, cơ chế ký bằng ESign và workflow hiện tại.
- Không thêm nút bàn phím và không thay đổi điều hướng.

## Cài bản vá
1. Sao lưu JSON trên iPhone trước khi nâng cấp.
2. Giải nén gói bản vá vào **thư mục gốc** Repository `GhiChuMau-iOS`, chép đè đúng đường dẫn tương ứng.
3. Dùng GitHub Desktop: Commit -> Push origin.
4. Chạy GitHub Actions, tải file IPA chưa ký, ký bằng ESign.
5. **Cài đè ứng dụng cũ** với cùng Bundle ID; không xóa app cũ trước.

Lưu ý: Đây là mã nguồn chưa ký, **không phải IPA đã được build**.

**Đồng bộ cấu hình build:** Giá trị Bundle ID mặc định trong cả hai cấu hình của `project.pbxproj` trước đây là `com.example.GhiChuMau`, trong khi GitHub Actions build với `com.ghichumau.notes`. Bản này đặt mặc định thành `com.ghichumau.notes` để bản build thủ công cũng nhất quán. Workflow hiện tại không thay đổi.
