# Ghi Chú Màu v1.4.6 — Đồng bộ giao diện và sửa vị trí popup

## Nội dung

1. **Thẻ ghi chú và checklist:** giữ cùng bố cục, màu, font và thông tin ngày giờ. Trong màn hình soạn thảo, vùng nhập hai loại ghi chú cùng chiếm phần lớn diện tích; tiêu đề hiển thị phù hợp với loại đang sửa.
2. **Popup đồng bộ:** các popup tự thiết kế trên trang chủ và chế độ chọn nhiều dùng cùng một kiểu header, các hàng thao tác, bo góc và bóng. Popup ngắn không chừa vùng trống lớn.
3. **Neo popup chính xác:** tất cả nút trên thanh chọn nhiều (ghim, khóa, nhãn, xóa và xóa vĩnh viễn), nút tròn thao tác dưới, nút ba chấm và nút Sắp xếp đều có vị trí neo riêng. Popup tự mở trên/dưới nút tùy theo diện tích màn hình; không dùng vị trí cố định hay lấy nhầm tọa độ nút khác.
4. **Giữ hành vi cũ:** nhấn giữ chọn nhiều, bỏ chọn hết để thoát; hai nút tạo riêng; bàn phím iOS thu tự nhiên (không thêm nút lạ). Các thao tác khác và dữ liệu cũ không đổi.

## Cập nhật bằng GitHub Desktop

1. Sao lưu ghi chú JSON trên iPhone, lưu sang ứng dụng Tệp.
2. Giải nén bản vá nhỏ, chép thư mục `GhiChuMau` lên thư mục repository trên Windows (ghi đè đúng file tương ứng).
3. GitHub Desktop: **Commit to main → Push origin**.
4. GitHub: **Actions → Ghi Chu Mau - Xuat IPA cho ESign → Run workflow**.
5. Tải IPA từ Artifacts, ký bằng chứng chỉ đang dùng trong ESign, cài đè ứng dụng hiện tại.

**Giữ nguyên Bundle ID `com.ghichumau.notes`. Tuyệt đối không gỡ ứng dụng cũ trước khi sao lưu/cài đè.**

## Lưu ý kiểm chứng

Bản vá đã qua kiểm tra cú pháp nhưng chưa có bản chạy thử trên Xcode hay iPhone. Hãy thử tất cả vị trí popup trên bản build mới; nếu một vị trí còn sai, gửi màn hình và tên nút tương ứng.
