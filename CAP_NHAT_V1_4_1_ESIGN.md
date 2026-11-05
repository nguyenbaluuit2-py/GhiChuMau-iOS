# Ghi Chú Màu v1.4.1 – Chọn nhiều bằng nhấn giữ + hai thanh thao tác

## Có gì mới?

- **Nhấn giữ** khoảng 0,48 giây lên một thẻ ghi chú hoặc danh sách việc cần làm để vào chế độ chọn nhiều, mục vừa nhấn được chọn ngay.
- Chạm các thẻ khác để chọn thêm, chạm lại mục đã chọn để bỏ chọn. **Bỏ chọn mục cuối cùng thì tự thoát** chế độ chọn nhiều và hiện lại hai nút tạo ghi chú/checklist.
- Trong chế độ chọn nhiều, **thanh biểu tượng nhanh ở trên như v1.4** vẫn có: ghim, khóa, nhãn, lưu trữ, xóa (hoặc khôi phục/xóa hẳn trong thùng rác).
- **Thanh tổng hợp phía dưới như v1.3** quay lại với nút **Thao tác** (menu đủ lựa chọn), số ghi chú đã chọn và nút **Bỏ chọn** để thoát ngay.
- Nút **Chọn tất cả** vẫn có trên danh sách. Khi đã chọn tất cả, nhấn **Bỏ chọn** cũng thoát chế độ chọn nhiều.
- Mở/đóng ghi chú không thay đổi thời gian sửa nếu không sửa nội dung hoặc thuộc tính. Các cải tiến cỡ chữ, font, tìm không dấu, ngày giờ tạo/sửa, khóa/ghim ghi chú vẫn được giữ nguyên.

## Cập nhật an toàn từ v1.4

1. Sao lưu JSON trong ứng dụng iPhone trước khi cập nhật.
2. Trên Windows, vào GitHub Desktop > Repository > Show in Explorer.
3. Nếu dùng **bản vá nhỏ**, chép file `GhiChuMau/NotesHomeView.swift` từ ZIP vào đúng thư mục tương ứng trong Repository và ghi đè. Nếu dùng **bản đầy đủ**, chép **nội dung bên trong ZIP** vào thư mục gốc Repository; không tạo lớp thư mục lồng nhau.
4. GitHub Desktop: kiểm tra Changes, Commit to main, Push origin. Nếu gặp `remote: fatal error in commit_refs` thì chưa phải lỗi Swift; kiểm tra trạng thái GitHub và thử Fetch origin rồi Push origin lại khi dịch vụ ổn định. Không Force Push.
5. Vào GitHub Actions, chạy workflow xuất IPA trên mã mới. Tải IPA khi build thành công.
6. Ký bằng ESign và cài đè (giữ **Bundle ID `com.ghichumau.notes`** và chứng chỉ/provisioning tương thích). **Không xóa ứng dụng cũ trước khi cài đè**.

## Kiểm tra sau cài đặt

- Nhấn giữ một ghi chú rồi chọn một checklist → hai thanh chức năng cùng hiện.
- Bỏ chọn cả hai bằng cách chạm lại từng thẻ → thanh chức năng biến mất, hai nút tạo mới hiện lại.
- Thử nút Bỏ chọn dưới cùng và nút Xong phía trên.
- Thử Ghim qua thanh trên và qua menu Thao tác dưới cùng.
- Mở ghi chú rồi thoát không sửa → thời gian sửa giữ nguyên.

Lưu ý: Linux có thể kiểm tra cú pháp Swift nhưng không có SwiftUI SDK để biên dịch toàn bộ iOS. Hãy sử dụng GitHub Actions / Xcode build để xác nhận IPA thực tế.
