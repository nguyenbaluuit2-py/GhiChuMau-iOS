# Ghi Chú Màu v1.2 — sửa màn hình soạn thảo và ghi chú rỗng

Bản này dựa trên ảnh chụp màn hình iPhone của người dùng và tiếp tục từ nguồn v1.1.

## Thay đổi
- Khi tạo ghi chú mới rồi đóng ngay, không còn lưu một thẻ trống.
- Nếu thêm các checklist rỗng, chúng không được lưu vào database hoặc xuất hiện trong nội dung xem trước.
- Ghi chú đã tồn tại **không** bị tự động xóa, kể cả ghi chú cũ đang trống.
- Màn hình ghi chú văn bản có gợi ý `Viết nội dung ghi chú...`.
- Checklist có thống kê `Đã xong X/Y`, cho phép xóa các mục đã hoàn thành.
- Màn hình soạn thảo dùng màu nhấn cam, hiện thông báo tự lưu hoặc ghi chú trống sẽ không lưu.
- Giữ nguyên tên app và Bundle ID mặc định `com.ghichumau.notes`.
- Không thay cấu trúc mã hóa JSON / backup v1, giữ tương thích ghi chú đã tạo.

## Hướng dẫn cập nhật (ESign)
1. **Sao lưu trước** trên ứng dụng hiện tại: Cài đặt → Tạo bản sao lưu JSON → Chia sẻ bản sao lưu. Giữ bản sao trên Tệp/iCloud.
2. Giải nén ZIP, chép **nội dung bên trong** vào repository GitHub Desktop `GhiChuMau-iOS` đang dùng. Nếu có yêu cầu, chọn Replace các tệp nguồn; không lồng thêm một thư mục dự án.
3. Trên GitHub Desktop: Commit to main → Push origin.
4. GitHub → Actions → Ghi Chu Mau - Xuat IPA cho ESign → Run workflow, Bundle ID **phải giữ nguyên** `com.ghichumau.notes` như bản đã cài.
5. Sau khi build Success, tải artifact IPA, đưa sang iPhone, dùng ESign ký với cấu hình tương thích bản trước rồi cài đè (nếu iOS cho phép).
6. **Không xóa bản cũ trước khi cài bản mới**, vì có thể mất toàn bộ ghi chú. Nếu iOS không cho nâng cấp, dừng lại và kiểm tra chữ ký và provisioning profile trước.

## Kiểm tra nhanh sau cập nhật
- Tạo ghi chú trống, bấm Xong: trang chủ không có thẻ mới.
- Tạo checklist, thêm dòng trắng rồi thoát: không tạo ghi chú trống.
- Ghi một nội dung và thoát: ghi chú được lưu; đóng và mở app lại vẫn tồn tại.
- Sửa ghi chú cũ, chọn màu và checklist: dữ liệu cũ vẫn đọc được.

## Giới hạn
Đã kiểm tra mã nguồn bằng trình phân tích cú pháp Swift và kiểm tra ZIP; chưa thể chạy Xcode iOS trong môi trường hiện tại. Build GitHub Actions là bước xác minh biên dịch thực tế. Không cần upload `.p12` hoặc `.mobileprovision` lên GitHub.
