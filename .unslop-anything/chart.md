# Ghi Chú Màu — Nguyên tắc UI/UX

- **Nền tảng:** ứng dụng iPhone native, SwiftUI, iOS 17+.
- **Hai tác vụ chính:** tạo/sửa ghi chú hoặc checklist; tìm và thao tác với nhiều ghi chú.
- **Nhận diện:** màu cam cho thao tác và các thẻ pastel có ý nghĩa phân loại; giữ nguyên tên Ghi Chú Màu.
- **Điều khiển đã quen:** nhấn giữ để chọn nhiều, thanh phím tắt phía trên, nút hành động tròn bên dưới, 2 nút Ghi chú mới/Việc cần làm riêng.
- **Popup:** gần nút vừa bấm, tự tránh mép màn hình, không phủ lớp nền tối trang chủ.
- **Bàn phím:** hành vi iOS tự nhiên, không thêm nút thu bàn phím phụ.
- **Dữ liệu:** không tự mất ghi chú, giữ Bundle ID, giữ ngày tạo; ngày sửa chỉ tăng khi thay đổi thật.
- **Ngoại lệ chủ ý:** màu pastel trên thẻ là bản sắc; không buộc toàn ứng dụng thành trắng/xám.
- **Cần hỏi trước khi đổi:** vị trí các nút quen thuộc, điều hướng 3 tab, màu thương hiệu, cơ chế lưu/khóa và định dạng sao lưu.
- **Chưa xác minh:** VoiceOver, chữ lớn nhất, dark mode và hiệu năng thực tế trên bản v1.4.7.

## Quy ước từ phản hồi ngày 02/12/2026
- Ưu tiên **tự động hóa có kiểm soát** để giảm thao tác trên Windows/GitHub, không tự bật workflow có thể tốn phút build nếu chưa có xác nhận.
- Khi sửa UI phải kiểm tra **cả nhóm thành phần liên quan** (ghi chú và checklist, chế độ lưới và danh sách, popup, Lịch, cỡ chữ).
- Sửa UI **không thay đổi dữ liệu, Bundle ID, cách cài đè bằng ESign**.
- **Không thêm nút thu bàn phím** và không thay đổi vị trí nút quen thuộc khi chưa được yêu cầu.
- Kiểm tra cú pháp, quét mã nguồn và trung thực về phần chưa được chạy trên Xcode/iPhone.

## Redesign v1.5.0 — 02/12/2026
- Kiểu sản phẩm: ghi chú và checklist iOS offline, thao tác chính tạo/xem/sửa nhanh và chọn nhiều.
- Phong cách: gọn, rõ, thân thiện; bảng màu cam + pastel vẫn là nhận diện.
- Điểm nhấn: thẻ ghi chú màu dễ nhận biết; biểu tượng loại nội dung và tiến độ checklist.
- Một nguồn quy chuẩn giao diện: `GhiChuMau/GCMDesignSystem.swift`.
- Các view cùng dùng `GCMIconAction`, `GCMActionCapsule`, `GCMFilterChip`, `GCMPopupRow`, `GCMEmptyMessage`, `GCMToolbarSymbol` khi thích hợp.
- Bộ popup chọn nhiều vẫn neo theo từng nút và không phủ tối. Menu chọn phông chữ, nhãn, lời nhắc trong trình soạn thảo tiếp tục dùng điều khiển Menu gốc iOS.
- Không đổi ba tab, vị trí hai nút tạo mới, nhấn giữ để chọn nhiều, Bundle ID, NotesStore, Models hay định dạng JSON.
- Không thêm nút ẩn bàn phím.

## v1.5.2 — 10/12/2026
- Người dùng yêu cầu thay hai nút tạo bằng dấu cộng giữa, trên thanh tab; popup hai lựa chọn neo phía trên. Giữ ba tab và chế độ chọn nhiều.
- Cỡ chữ: 90/100/130/150%, giữ giá trị lưu cũ để tương thích.
