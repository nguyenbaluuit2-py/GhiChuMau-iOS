# Ghi Chú Màu v1.4.7 — Unslop Anything (đợt tinh chỉnh nhẹ)

Nền tảng: **iOS / SwiftUI**, chạy qua GitHub Actions → IPA chưa ký → ESign.
Phạm vi: trang ghi chú (lưới/danh sách/chọn nhiều), popup, màn soạn ghi chú và checklist, Cài đặt.

## Chỉnh sửa đã thực hiện

1. Tăng **vùng chạm lên tối thiểu 44 × 44 pt** cho nút hoàn thành và xóa từng mục checklist, các ô chọn màu, nút cỡ chữ, nhắc nhở, thêm ảnh và gỡ ảnh. Kích thước biểu tượng vẫn giữ gần như cũ để tránh phình giao diện.
2. Thêm **nhãn VoiceOver có nội dung** cho hoàn thành/xóa mục checklist, trạng thái màu được chọn, trạng thái đã chọn của từng thẻ và nút đóng popup.
3. Nút Quay lại/Đóng trong popup dùng vùng bấm **44 × 44 pt** thay cho 28 × 44 pt, không thay đổi hành vi hoặc vị trí xuất hiện.
4. Trong màn Cài đặt, phiên bản được đọc từ **CFBundleShortVersionString** của IPA đang cài, không còn cố định ở `1.4.2`.
5. Tăng số phiên bản iOS lên **1.4.7, build 10**. Giữ Bundle ID `com.ghichumau.notes` và các mô hình dữ liệu nguyên vẹn.

## Những gì giữ nguyên

- Màu cam, thẻ pastel, nhấn giữ để chọn nhiều, thanh biểu tượng phía trên, nút ba chấm nổi ở dưới.
- Popup hiển thị gần nút đã nhấn, không phủ nền tối.
- Bàn phím iOS tự nhiên, **không thêm nút Ẩn bàn phím**.
- Cơ chế thời gian tạo/sửa, tìm kiếm tiếng Việt không dấu, ghi chú có khóa, sao lưu JSON.
- Không thay đổi cấu trúc database, tên file lưu hoặc cách ký ESign.

## Cập nhật trên Windows

1. **Sao lưu JSON** trong ứng dụng trên iPhone, giữ tệp riêng tư.
2. Giải nén bản vá, chép các tệp vào **đúng thư mục gốc** của Repository `GhiChuMau-iOS` (ghi đè tệp tương ứng).
3. GitHub Desktop → **Commit to main** → **Push origin**.
4. GitHub Actions → workflow xuất IPA → **Run workflow**.
5. Tải artifact IPA, chuyển sang iPhone và ký bằng ESign như trước; giữ cùng Bundle ID và chứng chỉ tương thích, **không xóa ứng dụng cũ**.

## Kiểm thử còn cần trên iPhone

- Chạm lần lượt 7 màu ghi chú, dấu kiểm checklist, xóa checklist, nút ảnh và nhắc nhở.
- Kiểm tra với **Cỡ chữ giao diện: Rất lớn**, cả lưới và danh sách.
- Dùng VoiceOver (Cài đặt iOS → Trợ năng) thử chọn/bỏ chọn ghi chú và nghe tên nút.
- So sánh popup từ Ghim/Khóa/Nhãn/Xóa/nút nổi: kiểm tra khoảng cách và khả năng bấm đóng.
- Mở rồi đóng không sửa: **giờ Sửa không đổi**.
- Thử sao lưu/khôi phục trên dữ liệu thử nghiệm trước khi dùng với dữ liệu quan trọng.

Các tệp Swift **đã qua bước kiểm tra cú pháp** bằng `swiftc -frontend -parse` trên Linux. Đây không phải build Xcode; IPA và hành vi thực tế phải được xác nhận bằng GitHub Actions và iPhone. Chưa đo hiệu năng runtime.
