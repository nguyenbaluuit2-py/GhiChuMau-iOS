# Ghi Chú Màu v1.6.0 (Build 18) — Tinh chỉnh giao diện & Sửa lỗi

Nâng cấp trực tiếp từ `v1.5.5` (Build 17). Giữ nguyên hoàn toàn Bundle ID `com.ghichumau.notes`, định dạng dữ liệu `notes.json`, ảnh, sao lưu JSON (version 1) và quy trình build IPA qua GitHub Actions + ESign.

## 1. Tinh chỉnh giao diện (UI/UX)
- **Popup kính mờ gọn gàng hơn (không làm tối nền):** Thay hộp trắng cố định `283pt` có thanh tiêu đề/nút `X` nặng nề bằng menu nổi `.regularMaterial` bo mềm, tự đo kích thước thật để neo sát nút bấm; bỏ thanh tiêu đề thừa ở menu ngắn (`Tạo mới`, `Sắp xếp`, `Ghim`, `Khóa`, `Mục ghi chú`); thêm dấu tick cam cho mục đang chọn và chấm màu pastel cho từng nhãn.
- **Chế độ chọn nhiều gọn sạch, không còn nền trắng che chữ:**
  - Loại bỏ vòng tròn trắng to đè góc phải thẻ ghi chú; chuyển dấu tích chọn vào ngay hàng tiêu đề trong thẻ + viền cam nổi bật cho thẻ đang chọn.
  - Bỏ lặp nút ở trên/dưới (số lượng đã chọn chỉ hiển thị 1 lần ở thanh trên cùng nút `Chọn tất cả / Bỏ hết` và `Xong`).
  - Thay thanh đáy đục + nút tròn `...` bằng **thanh viên thuốc nổi kính mờ** đặt gọn phía dưới gồm đủ các nút thao tác 1 chạm (`Ghim`, `Khóa`, `Nhãn`, `Lưu trữ`, `Xóa` / `Khôi phục`, `Xóa hẳn`).
- **Thẻ ghi chú đúng màu pastel:** Bỏ lớp phủ trắng 48% làm bạc màu thẻ; hiển thị rõ số mục checklist hoàn thành, số ảnh và giờ nhắc rút gọn.
- **Trình soạn thảo ghi chú thoáng hơn, không còn khối trắng dày ở đáy:**
  - Nền pastel đồng bộ từ thanh điều hướng tới đáy màn hình; khắc phục hoàn toàn lỗi Chế độ tối (Dark Mode) bị chữ trắng/placeholder mờ trên nền sáng.
  - Thu gọn thanh công cụ dưới đáy về 1 hàng mảnh cùng tông màu giấy; dải 7 màu ẩn gọn vào nút chọn màu dạng nổi; ngày tạo/sửa đưa xuống cuối trang ghi chú.
  - Chạm vào ảnh đính kèm để xem toàn màn hình.

## 2. Các lỗi kỹ thuật đã sửa
- **Sửa bộ chọn giờ nhắc nhở:** Thay `DatePicker` đặt trong `Menu` (không tương tác được trên iOS) bằng màn hình chọn ngày/giờ dạng lịch đồ họa kèm nút nhanh (`+1 giờ`, `+3 giờ`, `Sáng mai 08:00`) và nút `Bỏ nhắc nhở`.
- **Sửa lỗi xuất sao lưu JSON trên iPhone tiếng Việt:** Dùng định dạng ngày `yyyy-MM-dd` an toàn cho tên tệp (tránh ký tự `/` gây lỗi ghi tệp).
- **Tối ưu hiệu năng soạn thảo & quản lý ảnh:** Trì hoãn lưu đĩa 0.45 giây khi gõ (vẫn lưu ngay khi đóng/ẩn ứng dụng), đệm ảnh bằng `NSCache`, tự dọn ảnh thừa khi gỡ khỏi ghi chú, xóa thông báo cũ khi khôi phục sao lưu.
- **Sửa cuộn danh sách & trạng thái nhãn:** Tách cử chỉ chạm/nhấn giữ giúp cuộn mượt trên `ScrollView`; tự quay về `Tất cả` nếu nhãn đang mở bị xóa ở Cài đặt; ẩn nút `+` ở `Lưu trữ` và `Thùng rác`.
- **Thêm màu cho nhãn & tối ưu Lịch:** Cho phép chọn màu khi tạo nhãn mới và đổi màu nhãn trong Cài đặt; tối ưu lịch tháng, định dạng ngày tiếng Việt ổn định, chống vỡ dòng ở cỡ chữ lớn và thêm nút `+` tạo ghi chú nhanh theo ngày.

## Cách cập nhật (Windows + GitHub Desktop + ESign)
1. Trên iPhone, vào **Cài đặt → Tạo bản sao lưu JSON** để dự phòng an toàn.
2. Giải nén tệp `GhiChuMau-iOS-v1.6.0-BanVa.zip` và chép đè vào thư mục gốc repository của bạn (cho phép ghi đè các tệp trong `GhiChuMau/` và `GhiChuMau.xcodeproj/`).
3. Trong GitHub Desktop: **Commit → Push origin**.
4. Vào tab **Actions** trên GitHub, chạy workflow **Ghi Chu Mau - Xuat IPA cho ESign**, tải IPA và ký cài đè bằng ESign (giữ nguyên Bundle ID `com.ghichumau.notes`, không gỡ bản cũ).
