# Ghi Chú Màu v1.4.3

Ứng dụng ghi chú màu SwiftUI cho iPhone, hỗ trợ ghi chú, checklist, nhãn, tìm kiếm tiếng Việt không dấu, ghim, khóa giao diện Face ID/mật mã, ảnh, nhắc nhở, lịch, lưu trữ và sao lưu JSON ngoại tuyến.

- iOS 17 trở lên; mã nguồn SwiftUI dành cho Xcode.
- Phiên bản **1.4.3 (build 6)**.
- Bundle ID mặc định `com.ghichumau.notes`, giữ nguyên để cập nhật.
- Biên dịch IPA chưa ký qua workflow GitHub Actions; ký/cài qua ESign với profile hợp lệ.

## Thay đổi v1.4.3

- Nút tròn `...` **nổi ngoài thanh** chọn nhiều, nằm phía trên thanh chỉ chứa số lượng và `Bỏ chọn`.
- Bấm nút tròn mở pop-up gọn ngay tại chỗ, không mở sheet và không phủ lớp nền tối.
- Các nút nhanh ghim, khóa, gắn nhãn, xóa; menu góc phải và Sắp xếp ở trang chủ sử dụng popup không làm tối nền.
- Tắt hiệu ứng highlight tối khi bấm các nút của trang chủ; không tạo delay giả.
- Giữ cách chọn nhiều bằng nhấn giữ, giữ dữ liệu JSON và logic thời gian sửa của v1.4.2.

Đọc `CAP_NHAT_V1_4_3_ESIGN.md` và `KIEM_TRA_V1_4_3.md` để cập nhật và kiểm tra. **Không đăng tải bản sao lưu JSON, `.p12`, `.mobileprovision` lên GitHub.**

Bản này đã qua **kiểm tra cú pháp**, chưa qua **build Xcode/iPhone**. Popup của trang chủ không làm tối nền; một số giao diện hệ thống như Face ID có hiệu ứng riêng của iOS không thể tắt bằng cách sửa menu ứng dụng.

## Cập nhật v1.4.6

- Các nút Ghim/Khóa/Nhãn/Xóa, Thao tác, Sắp xếp và menu góc phải dùng một hệ popup đồng bộ về kiểu dáng, chiều rộng và cách định vị sát nút; popup ngắn không có khoảng trắng thừa.
- Ghi chú và danh sách việc cần làm dùng chung kích thước vùng soạn thảo, màu, phông chữ, thanh công cụ và trình bày ngày giờ.
- Không thêm nút ẩn bàn phím. Dữ liệu và Bundle ID giữ nguyên.
- Xem `CAP_NHAT_V1_4_6_ESIGN.md` và `KIEM_TRA_V1_4_6.md`.
- Phiên bản hiển thị trong ESign và Cài đặt iOS được đặt thành `1.4.6` (build `9`); Bundle ID không đổi.

## Tinh chỉnh Unslop Anything v1.4.7 (build 10)

- Nâng vùng chạm của các nút checklist, bảng màu, công cụ chỉnh sửa và nút đóng popup, không thay đổi vị trí nút quen thuộc.
- Bổ sung thông tin VoiceOver cho trạng thái chọn nhiều, checkbox và màu đang chọn.
- Thông tin phiên bản trong Cài đặt lấy từ IPA đang chạy, tránh sai lệch.
- Giữ nguyên Bundle ID, thiết kế ghi chú màu, phương thức xuất IPA và định dạng dữ liệu.
- Đọc `CAP_NHAT_V1_4_7_UNSLOP.md` và báo cáo trong `.unslop-anything/visits/`.
