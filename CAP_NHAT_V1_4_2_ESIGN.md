# GHI CHÚ MÀU v1.4.2 – HƯỚNG DẪN CẬP NHẬT (WINDOWS + ESIGN)

## Điểm mới so với v1.4.1

1. Chọn nhiều: nhấn giữ thẻ ghi chú/checklist; chạm thêm để chọn; bỏ chọn mục cuối tự thoát.
2. Giữ 5 nút nhanh ở phía trên (ghim, khóa, nhãn, lưu trữ, xóa).
3. Thanh dưới: bên trái là số ghi chú đã chọn, bên phải có **nút tròn cam dấu ba chấm** và **chữ Bỏ chọn ngay bên dưới**. Đây là hai nút bấm riêng.
4. Nút tròn mở **bảng thao tác (sheet) ổn định**, thay cho Menu nhiều tầng gắn vào thanh dưới; không chỉnh chọn nhiều khi mở bảng. Có thể Đóng để quay lại danh sách vẫn đang chọn.
5. Sau khi thực hiện một tác vụ từ bảng thao tác, chỉ thoát chọn nhiều **khi bảng đã đóng xong**, hạn chế nháy thanh dưới. Thao tác xóa có yêu cầu xác nhận.
6. Bố cục: thêm khoảng trống cuối bộ lọc nhãn, đồng bộ nút tạo ghi chú/checklist, ẩn biểu tượng ghim nằm dưới vòng chọn nhiều, cải thiện metadata và trạng thái trống của Lịch.
7. Cỡ chữ/phông chữ cũ giữ nguyên; phần xem trước chữ trong Cài đặt hiển thị trên nền riêng dễ nhìn.
8. Số phiên bản iOS cập nhật thành **1.4.2 (build 5)**; **Bundle ID và đường dẫn lưu ghi chú giữ nguyên**.

## Cài đè từ bản v1.4.1

1. **Trên iPhone**: Vào Cài đặt > Tạo bản sao lưu JSON > Chia sẻ bản sao lưu và lưu bản an toàn trong Tệp. JSON chưa mã hóa, có thể chứa nội dung ghi chú đã khóa.
2. **Trên Windows**: Giải nén ZIP, sao chép tất cả thư mục và tệp vào thư mục gốc repository `GhiChuMau-iOS` hiện có, cho phép ghi đè. Giữ nguyên thư mục `.git` ẩn.
3. Mở GitHub Desktop > Changes, kiểm tra file đã thay đổi > nhập summary `Update Ghi Chu Mau 1.4.2` > Commit to main > Push origin.
4. Mở GitHub > Actions > `Ghi Chu Mau - Xuat IPA cho ESign` > Run workflow. Để Bundle ID `com.ghichumau.notes` như bản đang cài, trừ khi provisioning profile của bạn yêu cầu ID khác.
5. Nếu build thành công, tải Artifact `GhiChuMau-unsigned-ESign-IPA`, giải nén và lấy file `.ipa`.
6. Chuyển IPA vào iPhone, dùng ESign ký với chứng chỉ `.p12` + `.mobileprovision` hiện có và cài đè, **không xóa bản cũ**.

## Kiểm tra trên iPhone

- Nhấn giữ ghi chú, chọn thêm ghi chú/checklist, chạm bỏ chọn hết xem có tự thoát.
- Bấm nút tròn dấu ba chấm ở thanh dưới nhiều lần; mở và đóng bảng thao tác mà vẫn giữ lựa chọn.
- Từ bảng thao tác, ghim/bỏ ghim, khóa/mở khóa, thay nhãn, lưu trữ, chuyển thùng rác.
- Thử các icon nhanh phía trên, đặc biệt bước xác nhận khi xóa.
- Mở ghi chú rồi bấm Xong không sửa; thời gian sửa **không được thay đổi**.
- Đổi cỡ chữ lớn; mở cả lưới và danh sách; kiểm tra dòng ngày giờ không đè lên nhau.
- Kiểm tra ghi chú cũ, checklist, lịch, nhãn, ảnh đính kèm và bản sao lưu.

**Tình trạng kiểm thử ở môi trường phát triển:** Đã chạy Swift parse và kiểm tra gói nguồn. Chưa thể thực hiện Xcode build hoặc kiểm thử trực tiếp trên iPhone trong môi trường Linux; GitHub Actions sẽ xác nhận build thực tế.
