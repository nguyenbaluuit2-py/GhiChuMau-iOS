# KIỂM TRA BẢN GHI CHÚ MÀU v1.4.2

Đã thực hiện trong môi trường Linux:

- Kiểm tra cú pháp tất cả file `.swift` với `swiftc -frontend -parse`: đạt.
- Kiểm tra `Info.plist` hợp lệ: đạt.
- Kiểm tra phần chọn nhiều và bảng thao tác mới có trong mã nguồn: đạt.
- `Models.swift`, `NotesStore.swift`, `Info.plist` và `.github/workflows/build-ipa.yml` **không thay đổi** so với bộ v1.4.1, nhằm duy trì cấu trúc dữ liệu và quy trình build.
- Kiểm tra toàn vẹn cả hai gói ZIP: đạt.

**Chưa thể kiểm tra ở môi trường này:** Xcode type-check/build cho iPhone, tốc độ thực tế của animation, Face ID, khả năng cài đè qua chứng chỉ ESign. GitHub Actions và iPhone thật cần xác nhận các bước này.

## Kiểm thử nhanh sau khi build IPA

1. Vào lưới, nhấn giữ một ghi chú → chọn đúng ghi chú; chạm một ghi chú khác → chọn thêm; chạm bỏ chọn hết → tự thoát.
2. Đang chọn 2 ghi chú: hai hàng nút phía trên và thanh dưới có nút ba chấm tròn nằm trên Bỏ chọn.
3. Bấm nút tròn ba chấm: bảng thao tác xuất hiện, không nháy/giật. Đóng bảng: vẫn còn 2 mục được chọn.
4. Từ bảng: Ghim/Bỏ ghim, Khóa/Bỏ khóa, Đặt nhãn, Lưu trữ, Xóa vào thùng rác (xác nhận), Khôi phục và Xóa vĩnh viễn trong Thùng rác.
5. Mở ghi chú, không sửa gì, đóng: ngày sửa không đổi. Sửa chữ thật: ngày sửa cập nhật, ngày tạo giữ nguyên.
6. Đổi cỡ chữ 4 mức; kiểm tra chế độ lưới/danh sách và ngày giờ không chồng chữ.
7. Đổi bộ lọc nhãn, tìm `hue no`, kiểm tra ghi chú cũ, lịch, bản sao lưu JSON.

**Nhắc lại:** Sao lưu JSON trước khi cài đè; giữ Bundle ID và profile ký tương thích. File sao lưu JSON không được mã hóa.
