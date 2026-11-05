# Ghi Chú Màu v1.1 — cập nhật an toàn từ v1.0

## Thay đổi dựa trên ảnh iPhone thực tế
- Đồng nhất màu nhấn cam với biểu tượng: nút tạo ghi chú, bộ lọc đang chọn, tab, ngày lịch đang chọn.
- Thêm sắp xếp ghi chú: **Mới chỉnh sửa**, **Mới tạo**, **Tên A–Z**.
- Hiển thị số ghi chú trong bộ lọc đang chọn.
- Ghi nhớ chế độ lưới/danh sách sau khi đóng mở ứng dụng. Điều chỉnh được ngay trong Cài đặt.
- Thẻ ghi chú gọn hơn và bo góc mềm.
- Thêm nhãn ngay trong Cài đặt, không chỉ qua menu trang chủ.
- Lịch có chú giải dấu chấm cam.

## Quan trọng: không mất dữ liệu
1. Trước khi cập nhật trên iPhone: vào **Cài đặt → Tạo bản sao lưu JSON → Chia sẻ bản sao lưu**; lưu tệp trong Files/iCloud Drive ở nơi an toàn.
2. Không xóa ứng dụng v1.0 trước khi cài phiên bản mới.
3. Giữ nguyên **Bundle ID `com.ghichumau.notes`** khi chạy Actions. Giữ nguyên chứng chỉ và provisioning profile dùng để ký bản cũ trong ESign nếu có thể. Nếu chữ ký hoặc Bundle ID không tương thích, iOS có thể yêu cầu thao tác khác; không gỡ bản cũ khi chưa sao lưu.
4. App vẫn dùng cùng cấu trúc lưu dữ liệu JSON cũ ở Application Support; nâng cấp này **không sửa định dạng database**.
5. Tải ZIP mã nguồn này, thay **toàn bộ nội dung** trong repo GitHub bằng nội dung của ZIP, đừng lồng thêm thư mục con. Trong GitHub Desktop **Commit to main → Push origin**.
6. Trên GitHub: **Actions → Ghi Chu Mau - Xuat IPA cho ESign → Run workflow** với Bundle ID như cũ. Tải Artifact, lấy IPA chưa ký, ký bằng ESign và cài đè khi có thể.

## Lưu ý
Đã kiểm tra tính toàn vẹn của mã nguồn và ZIP; chưa thể chạy Xcode trên môi trường tạo file, nên cần GitHub Actions xác nhận biên dịch. IPA thật chỉ có sau lượt Actions chạy thành công.
