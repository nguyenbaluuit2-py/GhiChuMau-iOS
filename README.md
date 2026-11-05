# Ghi Chu Mau iOS 1.4

> Ban nang cap chon nhieu bang nhan giu va thoi gian sua chinh xac. Doc `CAP_NHAT_V1_4_ESIGN.md` truoc khi cai de.

# Ghi Chú Màu v1.3 — iOS SwiftUI / ESign

Ứng dụng ghi chú màu có tên và thiết kế riêng, lấy cảm hứng từ cách tổ chức ghi chú của WeNote, không liên kết với nhà phát triển WeNote.

## Tính năng

- Ghi chú văn bản, checklist, 7 màu thẻ, nhãn, ghim, lưu trữ, thùng rác, khôi phục.
- **Mới v1.3:** cỡ chữ ứng dụng; cỡ chữ và phông chữ ghi chú; chọn nhiều ghi chú để thao tác hàng loạt; tìm kiếm tiếng Việt không dấu; hiển thị ngày giờ tạo/lưu; khóa từng ghi chú qua Face ID/mật mã; hai nút `Ghi chú mới` và `Việc cần làm` riêng biệt.
- Chèn ảnh, lịch ghi chú, nhắc việc bằng thông báo iOS, khóa toàn ứng dụng, lưu offline và xuất/nhập sao lưu JSON.
- Các dữ liệu ghi chú cũ được đọc theo cấu trúc JSON v1 và giữ nguyên thời gian tạo.

Chưa có: đồng bộ iCloud, widget, ghi âm, ghi chú rich text, mã hóa riêng từng ghi chú hoặc chuyển dữ liệu tự động từ WeNote.

## Hướng dẫn nâng cấp

**Đọc `CAP_NHAT_V1_3_ESIGN.md` trước khi chép mã nguồn vào repository.**

Quy trình: Windows → GitHub Desktop → GitHub Actions (Mac runner) → IPA chưa ký → ESign trên iPhone với chứng chỉ riêng. IPA không nằm trong source ZIP này.

**Đảm bảo sao lưu JSON trước khi cập nhật; giữ Bundle ID `com.ghichumau.notes`; không xóa app cũ trước khi cài đè.**

## Bảo vệ dữ liệu

Khóa từng ghi chú yêu cầu Face ID hoặc mật mã khi mở, che nội dung xem trước và nội dung thông báo. Đây là khóa giao diện, không phải mã hóa độc lập từng ghi chú. Sao lưu JSON chứa cả ghi chú khóa dưới dạng văn bản dữ liệu có thể đọc được; hãy bảo quản tệp này cẩn thận. Không đăng chứng chỉ hay bản sao lưu lên GitHub.

## Trạng thái kiểm thử

Đã kiểm tra cú pháp Swift, Info.plist, thử nghiệm tìm kiếm không dấu và tương thích giải mã JSON cũ với Swift Foundation. **Chưa thể chạy Xcode thực tế trong môi trường hiện tại**. Hãy chạy workflow GitHub Actions để xác nhận biên dịch cho iPhone.

Yêu cầu: iOS 17 trở lên. App SwiftUI tên `Ghi Chú Màu`, version `1.3` build `3`.


## Bản 1.4.1

Xem `CAP_NHAT_V1_4_1_ESIGN.md`: nhấn giữ để chọn nhiều, bỏ chọn cuối tự thoát, **thanh nhanh trên + thanh tổng hợp dưới**.
