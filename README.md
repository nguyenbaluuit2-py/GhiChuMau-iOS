# Ghi Chú Màu — iOS SwiftUI, bản dựng cho ESign

Ứng dụng ghi chú tiếng Việt có giao diện thẻ màu lấy cảm hứng từ WeNote, tên và thiết kế riêng; không liên kết với nhà phát triển WeNote.

## Tính năng bản 1.0

- Ghi chú văn bản và checklist
- 7 màu ghi chú; nhãn; lọc và tìm kiếm
- Ghim, lưu trữ, thùng rác, khôi phục
- Chèn ảnh; lịch ghi chú; nhắc việc bằng thông báo iOS
- Khóa toàn bộ ứng dụng bằng Face ID/Touch ID/mật mã iPhone
- Tự lưu offline; xuất và nhập sao lưu JSON gồm dữ liệu và ảnh

Chưa có: iCloud, widget, ghi âm, nhắc lặp lại, rich text, khóa riêng từng ghi chú, chuyển dữ liệu trực tiếp từ WeNote.

## Cách tạo IPA trên Windows và ký bằng ESign

Đọc ngay **[HUONG_DAN_ESIGN.md](HUONG_DAN_ESIGN.md)**.

Bộ project có sẵn `.github/workflows/build-ipa.yml`. GitHub Actions có thể tạo `GhiChuMau-unsigned-ESign.ipa` sau khi chạy thành công; không cần macOS tại nhà và không cần tải chứng chỉ lên GitHub. **Bộ source ZIP này không chứa IPA đã biên dịch.**

## Cấu trúc

`GhiChuMau.xcodeproj` là project Xcode; `GhiChuMau/` chứa SwiftUI, mô hình dữ liệu, lưu trữ và assets. Build deployment iOS 17 trở lên. `GhiChuMau/GhiChuMauApp.swift` là điểm khởi chạy.

## Trạng thái kiểm tra

Đã kiểm tra cú pháp nguồn Swift bằng trình phân tích cú pháp Swift, định dạng Info.plist và cấu trúc dự án trên môi trường không có Xcode. **Chưa thể kiểm tra liên kết framework iOS hay chạy ứng dụng trên thiết bị**, vì cần Xcode/macOS hoặc workflow GitHub Actions có quyền chạy trong repo của bạn.

Dữ liệu được lưu trong vùng riêng của ứng dụng. Khóa sinh trắc học là lớp khóa giao diện, không phải mã hóa đầu-cuối. Trước khi dùng chính thức, hãy kiểm thử và sao lưu dữ liệu.

## Nâng cấp 1.1
Xem `CAP_NHAT_V1_1_ESIGN.md` để cập nhật từ phiên bản đã cài, giữ Bundle ID và sao lưu dữ liệu trước khi ký lại.
