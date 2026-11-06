# Ghi Chú Màu v1.4.2

Ứng dụng ghi chú màu SwiftUI cho iPhone, hỗ trợ ghi chú văn bản, checklist, nhãn, tìm kiếm tiếng Việt không dấu, ghim, khóa giao diện bằng Face ID/mật mã iPhone, ảnh, nhắc nhở, lịch, lưu trữ và sao lưu JSON ngoại tuyến.

- **Yêu cầu:** iOS 17 trở lên.
- **Phiên bản ứng dụng:** 1.4.2 (build 5).
- **Bundle ID mặc định:** `com.ghichumau.notes` (giữ nguyên để cài đè).
- **Tạo IPA:** GitHub Actions chạy Xcode → xuất `GhiChuMau-unsigned-ESign.ipa` chưa ký.
- **Cài iPhone:** Ký IPA trong ESign bằng chứng chỉ `.p12` và `.mobileprovision` hợp lệ.

## Thay đổi bản 1.4.2

1. Nhấn giữ ghi chú/checklist để chọn nhiều; chạm lại mục cuối cùng để tự thoát.
2. Giữ năm nút thao tác nhanh ở phía trên khi chọn nhiều.
3. Thanh dưới có **nút Thao tác tròn dấu ba chấm** nằm trên nút **Bỏ chọn**; các vùng chạm tách biệt.
4. Nút Thao tác mở bảng thao tác riêng thay vì `Menu` nhiều tầng, tránh đổi layout khi mở và giảm nguy cơ nhấp nháy.
5. Cải thiện header, chip nhãn, metadata thời gian, nút tạo ghi chú/checklist, Lịch và phần xem trước phông chữ trong Cài đặt.
6. Giữ nguyên cấu trúc dữ liệu JSON, cách xác định ngày tạo/ngày sửa và workflow xuất IPA của v1.4.1.

## Cập nhật từ v1.4.1

- Đọc **`CAP_NHAT_V1_4_2_ESIGN.md`** để cập nhật bằng Windows, GitHub Desktop, GitHub Actions và ESign.
- Đọc **`KIEM_TRA_V1_4_2.md`** để biết các kiểm tra đã chạy và các phép thử còn cần trên iPhone.
- Chọn ZIP bản vá nhỏ nếu repository hiện đang dùng **v1.4.1 đúng như bộ mã nguồn đã bàn giao trước**; nếu không chắc, dùng ZIP toàn bộ dự án.

**Quan trọng:** Sao lưu JSON trước khi nâng cấp và không gỡ ứng dụng cũ. JSON sao lưu chưa mã hóa và có thể chứa nội dung các ghi chú đã khóa. Không đưa chứng chỉ và bản sao lưu cá nhân lên GitHub.

Đây là một ứng dụng độc lập lấy cảm hứng từ cách tổ chức ghi chú màu, không liên kết với nhà phát triển WeNote. Bản nguồn đã qua kiểm tra cú pháp Swift, nhưng chưa được biên dịch và kiểm thử thực tế bằng Xcode/iPhone trong môi trường tạo gói.
