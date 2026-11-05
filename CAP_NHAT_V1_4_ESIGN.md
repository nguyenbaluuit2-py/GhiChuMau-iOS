# Ghi Chú Màu 1.4 - Chọn nhiều bằng nhấn giữ và lưu thời gian sửa chính xác

## Những thay đổi từ 1.3

1. Ở trang **Ghi chú**, nhấn và giữ khoảng nửa giây lên bất kỳ thẻ ghi chú hoặc thẻ danh sách việc cần làm. Ứng dụng lập tức chuyển sang chế độ chọn nhiều và đánh dấu thẻ vừa giữ. Máy rung nhẹ khi nhận thao tác.
2. Khi đã ở chế độ chọn nhiều, chạm các thẻ khác để chọn/bỏ chọn. Thanh **biểu tượng phía trên** hiển thị các chức năng **Ghim / Bỏ ghim**, **Khóa / Bỏ khóa**, **Gắn nhãn**, **Lưu trữ / Bỏ lưu trữ**, **Chuyển vào thùng rác**. Tại thùng rác có **Khôi phục** và **Xóa vĩnh viễn**. Nút **Xong** hoặc dấu X thoát chế độ chọn nhiều. Nút "Chọn tất cả" vẫn có ở bên trên danh sách.
3. Trong chế độ chọn nhiều, hai nút tạo ghi chú / danh sách việc cần làm được ẩn để tránh bấm nhầm.
4. **Ngày tạo** của ghi chú được giữ nguyên. **Ngày sửa gần nhất** chỉ thay đổi khi có nội dung hoặc thuộc tính thực sự khác với phiên bản đã lưu (ví dụ sửa tiêu đề/nội dung, đánh dấu hoàn thành, đổi màu, ghim, khóa, nhãn, lưu trữ).
5. Chỉ mở ghi chú, đọc, bấm **Xong** hoặc chọn lặp lại trạng thái đã có sẽ **không** làm mới thời gian sửa. Kể cả một checklist cũ có dòng trống, chỉ mở và đóng cũng không làm thay đổi thời gian.
6. Dữ liệu JSON và Bundle ID **không đổi** so với 1.3. Không tự xóa dữ liệu, không đổi vị trí thư mục lưu.

## Cập nhật từ Windows sang iPhone bằng ESign

1. Trên iPhone, vào **Cài đặt > Tạo bản sao lưu JSON**. Lưu tệp sao lưu an toàn trong Tệp / iCloud Drive trước khi cập nhật.
2. Trên Windows, giải nén ZIP bản 1.4. Trong GitHub Desktop, mở **Repository > Show in Explorer** của dự án `GhiChuMau-iOS`.
3. Sao chép **toàn bộ nội dung** của thư mục đã giải nén vào **thư mục gốc** repository (bao gồm thư mục ẩn `.github` nếu cần), chọn ghi đè. **Không** chép cả thư mục bao ngoài để tránh lồng thư mục dự án.
4. Quay lại GitHub Desktop, kiểm tra **Changes**, nhập `Update Ghi Chu Mau 1.4 - long press select and timestamps`, bấm **Commit to main** rồi **Push origin**.
5. Mở GitHub > repository > **Actions > Ghi Chu Mau - Xuat IPA cho ESign**. Chạy **Run workflow** trên nhánh `main`. Dùng **Bundle ID `com.ghichumau.notes`** như bản đang cài.
6. Khi hiện dấu tích xanh, tải **Artifacts** > giải nén ra file `GhiChuMau-unsigned-ESign.ipa`.
7. Chuyển IPA vào iPhone, ký trong ESign bằng `.p12` và `.mobileprovision` hợp lệ, cài đè lên ứng dụng cũ **với cùng Bundle ID**. Không gỡ bản cũ trước khi cập nhật.

**Lưu ý:** Cú pháp Swift đã được kiểm tra trên môi trường hiện tại, nhưng bản này chưa được biên dịch trực tiếp với Xcode/iPhone. Chạy GitHub Actions mới là bước xác nhận build iOS. Nếu báo lỗi, gửi đoạn `error:` trong log để sửa đúng nguyên nhân.

## Các thao tác nên thử sau khi cập nhật

- Nhấn giữ thẻ ghi chú, xác nhận có dấu chọn và các nút biểu tượng ở trên.
- Chọn thêm một thẻ checklist, thử ghim cả hai, bỏ chọn và xem thẻ được ghim.
- Mở ghi chú có ngày sửa cũ, không nhập gì, bấm Xong: ngày sửa phải giữ nguyên.
- Thực sự sửa một chữ hoặc đổi màu, bấm Xong: ngày sửa cập nhật, ngày tạo không thay đổi.
- Chọn ghi chú đã ghim và bấm ghim lại: ngày sửa không đổi nếu trạng thái vẫn giữ nguyên.
