# Ghi Chú Màu v1.5.0 — Redesign toàn bộ UI/UX

**Nguồn:** v1.4.8 (không đổi lưu trữ dữ liệu).
**Định hướng:** iOS native, đồng bộ hệ thống thành phần; màu cam và 7 màu pastel là nhận diện; bấm thoải mái; ít thành phần thừa.

## Đã thực hiện trong mã nguồn

1. Thêm `GhiChuMau/GCMDesignSystem.swift` làm nơi quản lý tập trung màu, độ bo, khoảng cách, font và 6 cấu phần dùng chung.
2. Trang chủ: header, nút hành động, hai nút tạo mới, nhãn lọc, trạng thái trống và menu thao tác đồng nhất.
3. Thẻ ghi chú/checklist: dùng chung bố cục, màu và metadata; icon loại ghi chú; checklist có thống kê hoàn thành; thông tin ghi chú khóa được ẩn.
4. Popup chọn nhiều: hàng thao tác dùng chung `GCMPopupRow`, tự co chiều cao, cập nhật phép tính định vị tương ứng với chiều cao hàng mới; danh sách nhiều nhãn cuộn với giới hạn chiều cao phù hợp.
5. Màn chỉnh sửa: giữ nguyên vị trí và chức năng, đồng bộ viền, lề, icon, thanh công cụ, cỡ tiêu đề; ghi chú và checklist dùng một form. Vùng nội dung nền pastel đọc được cả ở chế độ tối.
6. Lịch: nút chuyển tháng, thẻ lịch, thông báo trạng thái trống và màu nhấn theo cùng hệ thống.
7. Cài đặt: giữ nguyên tất cả chức năng nhưng đưa mô tả dài về footer của nhóm, giảm hàng văn bản thừa; đồng bộ nền, màu nhấn và vùng chạm.
8. Phiên bản marketing `1.5.0`, build `12`.

## Giữ nguyên
- Toàn bộ mã nguồn `Models.swift`, `NotesStore.swift`, `Info.plist`, workflow GitHub Actions, Bundle ID `com.ghichumau.notes`.
- Không đổi đường dẫn lưu dữ liệu, kiểu dữ liệu JSON, Face ID, nhắc nhở, ảnh, nhãn, lịch, tìm kiếm và chức năng chọn nhiều.
- Không thêm nút thu bàn phím, không thêm thư viện bên ngoài, không thay đổi tab và các vị trí điều khiển quen thuộc.

## Kiểm tra và giới hạn
- Kiểm tra cú pháp Swift (`swiftc -frontend -parse`): đạt.
- Kiểm tra file trong Xcode project có đăng ký vào Sources: đạt.
- Kiểm tra mã lưu trữ/Models/Info.plist/workflow không đổi: đạt.
- Chưa chạy Xcode macOS, chưa cài thử IPA, chưa đo hiệu năng, chưa chạy VoiceOver/đổi cỡ chữ trên iPhone thật.
- **Bước đầu tiên sau khi Push:** cần GitHub Actions xác nhận biên dịch trước khi ký/cài IPA bằng ESign.

## Cập nhật từ v1.4.8 trên Windows
1. Trên iPhone xuất bản sao lưu JSON an toàn.
2. Giải nén `GhiChuMau_v1_5_0_Redesign_BanVa_Tu_v1_4_8.zip`.
3. Trong GitHub Desktop: Repository → Show in Explorer.
4. Sao chép các file/thư mục từ bản vá vào thư mục gốc Repository và cho phép ghi đè.
5. GitHub Desktop: Commit → Push origin.
6. GitHub Actions: chạy workflow xuất IPA hiện tại.
7. Tải IPA khi build thành công; ký ESign, giữ Bundle ID và cài đè app cũ. Không gỡ app cũ trước.

## Kiểm thử chấp nhận trên iPhone
- Ghi chú văn bản ngắn/dài: cuộn, nhập, bàn phím, không che dòng cuối.
- Checklist: thêm/xóa/đánh dấu, bàn phím và vùng chạm.
- Lưới/danh sách: màu pastel, tiêu đề, hai dòng thời gian và icon khóa/ghim.
- Chọn nhiều: nhấn giữ, nút ghim/khóa/nhãn/xóa phía trên, nút tròn nổi dưới.
- Popup tại mỗi nút và gần mép màn: xuất hiện đúng phía trên/dưới, không tối nền, đóng không mất lựa chọn.
- Lịch: chọn ngày, chuyển tháng, mở ghi chú có khóa.
- Cài đặt: cỡ chữ nhỏ/lớn, khóa ứng dụng, sao lưu/khôi phục.
- Dữ liệu trước nâng cấp: ghi chú và ảnh còn nguyên; mở rồi đóng không chỉnh sửa thì thời gian sửa không đổi.
