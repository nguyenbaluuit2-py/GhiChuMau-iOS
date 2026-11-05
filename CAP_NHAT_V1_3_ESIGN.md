# Ghi Chú Màu v1.3 — nâng cấp ghi chú, kiểu chữ và quản lý nhiều ghi chú

**Dành cho người đã cài bản 1.0, 1.1 hoặc 1.2 bằng ESign trên iPhone.**

## 1. Chức năng mới

1. **Cỡ chữ của giao diện**: Cài đặt → Giao diện và chữ viết → Cỡ chữ giao diện (Nhỏ, Vừa, Lớn, Rất lớn). Áp dụng cho nội dung giao diện do app vẽ; một số mục điều hướng hệ thống vẫn theo cỡ chữ iOS.
2. **Cỡ chữ nội dung ghi chú**: thanh trượt 13–28 pt trong Cài đặt, có thể tăng/giảm trực tiếp trong màn hình soạn thảo qua nút `Aa` / `textformat.size` ở thanh dưới. Áp dụng cho các ghi chú hiện có, không làm thay đổi dữ liệu văn bản.
3. **Phông chữ ghi chú**: Mặc định iPhone / Bo tròn / Có chân / Avenir Next / Đơn cách. Đổi trong Cài đặt hoặc menu soạn thảo. Lựa chọn áp dụng chung cho mọi ghi chú.
4. **Chọn nhiều ghi chú**: Ở trang Ghi chú → Chọn → đánh dấu nhiều thẻ hoặc Chọn tất cả → Thao tác: Ghim, Bỏ ghim, Khóa, Bỏ khóa, Gắn nhãn, Lưu trữ, Chuyển vào thùng rác. Trong Thùng rác có thể chọn nhiều để khôi phục hoặc xóa vĩnh viễn.
5. **Tìm kiếm không dấu**: `hue no` tìm `Huế nợ`, `dien thoai` tìm `Điện thoại`, `da nang` tìm `Đà Nẵng`. Không phân biệt chữ hoa/thường, có xử lý `đ` thành `d`. Nội dung các ghi chú đã khóa không xuất hiện trong kết quả tìm kiếm.
6. **Ngày giờ tạo và sửa**: hiển thị ngay trên thẻ ghi chú và trong màn hình soạn thảo, định dạng `dd/MM/yyyy HH:mm`. Khi sửa ghi chú, giờ tạo ban đầu không thay đổi.
7. **Ghim ghi chú**: nút `•••` của ghi chú → Ghim/Bỏ ghim; các ghi chú ghim hiện trước. Có thể ghim hàng loạt.
8. **Khóa từng ghi chú**: nút `•••` → Khóa ghi chú; khi mở lại phải dùng Face ID hoặc mật mã iPhone. Thẻ sẽ ẩn tiêu đề/nội dung, và thông báo nhắc nhở không lộ nội dung. Khi ứng dụng chuyển ra nền, ghi chú khóa đang mở phải xác thực lại.
9. **Hai nút tạo riêng biệt**: `Việc cần làm` và `Ghi chú mới` ở cuối trang Ghi chú; không cần mở menu dấu + như trước.
10. Giữ nguyên toàn bộ tính năng của các bản cũ: thẻ màu, lịch, nhắc nhở, ảnh, nhãn, sao lưu JSON, checklist, tự lưu.

## 2. QUAN TRỌNG: khóa ghi chú và dữ liệu riêng tư

- Khóa ghi chú là **lớp bảo vệ truy cập trên giao diện bằng Face ID/mật mã iPhone**, **không phải mã hóa độc lập nội dung từng ghi chú trong cơ sở dữ liệu**. Dữ liệu trong vùng riêng của iOS có file protection, nhưng không phải mã hóa đầu-cuối riêng cho từng ghi chú.
- Bản sao lưu JSON **KHÔNG được mã hóa**, bao gồm nội dung các ghi chú đã khóa. Cần cất tệp sao lưu ở nơi tin cậy và không chia sẻ tùy tiện.
- Ghi chú khóa không được tìm kiếm theo nội dung trước khi xác thực. Để tìm một ghi chú khóa, vào danh sách, mở khóa, rồi đọc.
- Nên dùng mật mã/Face ID của iPhone, không dùng ghi chú khóa này để lưu mật khẩu có giá trị cao nếu cần mức bảo vệ mật mã chuyên dụng.

## 3. Cách cập nhật trên Windows (không cần Mac)

1. **Sao lưu trước** trên iPhone: Ghi Chú Màu → Cài đặt → **Tạo bản sao lưu JSON** → **Chia sẻ bản sao lưu** → lưu vào ứng dụng Tệp (có thể lưu thêm vào nơi dự phòng).
2. Trên Windows, giải nén `GhiChuMau_v1_3_ESign_FullSource.zip`.
3. Mở GitHub Desktop → repository `GhiChuMau-iOS` → **Repository → Show in Explorer**.
4. **Sao chép các tệp/thư mục bên trong** thư mục đã giải nén vào **thư mục gốc** repository đang dùng. Chấp nhận ghi đè mã nguồn cùng tên. Không sao chép nguyên thư mục chứa dự án khiến dự án lồng 2 cấp; không xóa thư mục `.git` của repo.
5. Quay lại GitHub Desktop: **Summary** nhập `Update Ghi Chu Mau v1.3` → **Commit to main** → **Push origin**.
6. Trên trang GitHub → **Actions** → `Ghi Chu Mau - Xuat IPA cho ESign` → **Run workflow**. Giữ Bundle ID **`com.ghichumau.notes`** (giống bản hiện cài trên iPhone).
7. Khi build xanh `Success`, bấm vào **Artifacts** → tải gói `GhiChuMau-unsigned-ESign-IPA` → giải nén lấy `GhiChuMau-unsigned-ESign.ipa`.
8. Chuyển IPA sang iPhone, mở **ESign**, nhập IPA → ký bằng chứng chỉ `.p12` + `.mobileprovision` đã cài sẵn → **Cài đặt**.
9. **Không gỡ ứng dụng cũ trước khi cài đè.** Để giữ dữ liệu, Bundle ID và định danh ký/app group phải tương thích với bản cũ. Nếu iPhone báo không thể cài đè, dừng lại và kiểm tra chứng chỉ thay vì xóa app.

**Không đưa file `.p12`, `.mobileprovision`, mật khẩu chứng chỉ hay các tệp sao lưu cá nhân lên repository GitHub.** Bộ dự án này không cần chứng chỉ để build IPA chưa ký.

## 4. Kiểm tra nhanh sau cập nhật

- Vào Cài đặt → đổi Cỡ chữ giao diện và Cỡ chữ nội dung → kiểm tra trang chủ và màn hình soạn thảo.
- Đổi phông từ Mặc định sang Có chân hoặc Bo tròn; mở ghi chú cũ xem thay đổi.
- Tạo hai ghi chú `Đà Nẵng` và `Điện thoại`: tìm `da nang`, `dien thoai` để đối chiếu.
- Bấm `Chọn` → chọn 2 ghi chú → `Thao tác → Ghim`, kiểm tra chúng lên trên.
- Mở ghi chú → `••• → Khóa ghi chú` → quay trang chủ; nội dung phải ẩn. Mở lại để xác thực Face ID/mật mã. Xem nhật ký ngày tạo và ngày lưu cuối.
- Kiểm tra nút `Ghi chú mới` và `Việc cần làm` hoạt động riêng, ghi chú rỗng không lưu.
- Đóng hẳn rồi mở lại app, kiểm tra các ghi chú cũ còn nguyên.

## 5. Trạng thái kiểm tra

- Đã kiểm tra cú pháp tất cả tệp `.swift` bằng trình phân tích Swift.
- Đã chạy thử logic tìm tiếng Việt không dấu bằng Foundation trên Linux.
- Đã thử giải mã JSON ghi chú v1 cũ và mã hóa/giải mã v1.3 bằng Swift Foundation; xác nhận `createdAt` được giữ và ghi chú cũ mặc định chưa khóa.
- Đã kiểm tra Info.plist và tính toàn vẹn của ZIP.
- **Chưa kiểm thử biên dịch Xcode/iOS trong môi trường này**; bước GitHub Actions sau khi bạn cập nhật sẽ xác nhận toàn bộ SwiftUI biên dịch được hay không.

Tên app và Bundle ID mặc định không đổi; phiên bản đặt **1.3 (build 3)**.
