# Ghi Chú Màu v1.4.3 - Nút Thao tác nổi và menu không làm tối nền

Bản này tiếp tục trực tiếp từ **v1.4.2**, không phải bản IPA được biên dịch sẵn. iOS 17+, SwiftUI, cùng Bundle ID `com.ghichumau.notes`.

## Hai thay đổi theo yêu cầu

1. **Nút tròn Thao tác tách hẳn khỏi thanh dưới:** nút tròn màu cam có dấu ba chấm nằm nổi riêng phía trên. Thanh dưới chỉ còn `X đã chọn` bên trái và `Bỏ chọn` bên phải. Nút tròn cách thanh dưới một khoảng trống rõ ràng.
2. **Menu bật lên tại chỗ, không phủ nền tối:** nhấn nút tròn mở popup nhỏ ngay phía trên, thay vì `sheet` hay `Menu` hệ thống. Popup có các tác vụ ghim, khóa, nhãn, lưu trữ, xóa; chạm ra ngoài để đóng, không mất lựa chọn. Không có lớp nền đen phía sau và không dùng hiệu ứng tối khi nhấn các nút ở trang ghi chú/chọn nhiều.

Các nút ghim/khóa/nhãn trên thanh nhanh phía trên cũng dùng popup nhẹ thay vì Menu hệ thống. Menu `...` góc trên phải và `Sắp xếp` của trang chủ được đổi sang popup tương tự để giao diện nhất quán.

**Lưu ý về hệ thống:** Xác thực Face ID, các hộp thoại bảo mật và màn soạn thảo vẫn có thể được iOS hiển thị theo cách hệ thống, bao gồm làm tối nền. Bản này loại bỏ việc làm tối nền bởi các pop-up của **trang chủ/chế độ chọn nhiều** chứ không vô hiệu hóa hiệu ứng hệ thống trên toàn iOS.

## Phần giữ nguyên

- Nhấn giữ để chọn nhiều; bỏ chọn mục cuối tự thoát.
- Các nút nhanh phía trên khi chọn nhiều.
- Ghi chú/checklist, tìm không dấu, phông chữ/cỡ chữ, ghim, khóa, lịch, nhắc nhở và sao lưu.
- Ngày tạo và thời gian sửa chỉ cập nhật khi thật sự có thay đổi; `NotesStore.swift` và `Models.swift` hoàn toàn không chỉnh.
- Định dạng JSON và nơi lưu dữ liệu; không tự động xóa ghi chú khi cập nhật.

## Cập nhật bằng GitHub Desktop trên Windows

1. Trên iPhone vào **Cài đặt > Tạo bản sao lưu JSON** và lưu tệp vào chỗ riêng an toàn. JSON chưa mã hóa, có thể chứa ghi chú đã khóa. **Không tải bản sao lưu hay chứng chỉ `.p12` lên GitHub.**
2. Tải ZIP bản vá từ v1.4.2 và giải nén.
3. Trong GitHub Desktop chọn **Repository > Show in Explorer**, chép đúng hai đường dẫn từ ZIP vào repository, cho phép ghi đè:
   - `GhiChuMau/NotesHomeView.swift`
   - `GhiChuMau.xcodeproj/project.pbxproj`
   (Có thể chép thêm README và hướng dẫn.)
4. Bấm **Commit to main > Push origin**.
5. Vào GitHub Actions, chọn workflow **Ghi Chu Mau - Xuat IPA cho ESign**, bấm **Run workflow**. Tải artifact khi có tích xanh, giải nén lấy `.ipa`.
6. Chuyển IPA sang iPhone, dùng ESign ký với chứng chỉ sẵn có; giữ Bundle ID `com.ghichumau.notes`, sau đó cài đè. **Không gỡ bản đang cài.**

## Kiểm tra trên iPhone

- Nhấn giữ một thẻ, chọn thêm, rồi bỏ chọn hết: thoát chọn nhiều.
- Khi chọn nhiều, nút tròn **nằm bên ngoài phía trên thanh Bỏ chọn**, không nằm trong thanh.
- Nhấn tròn `...`: popup xuất hiện ngay, **không có lớp tối phủ màn hình**; nhấn ngoài để đóng, lựa chọn còn nguyên.
- Nhấn các nút ghim/khóa/nhãn ở thanh phía trên: popup thống nhất và không có màn tối.
- Nhấn menu của trang chủ và Sắp xếp: có popup nhỏ, không làm tối nền.
- Thực hiện tác vụ: thay đổi đúng dữ liệu; xóa có bước xác nhận bên trong popup.
- Mở rồi đóng ghi chú không sửa: thời gian sửa giữ nguyên.

**Kiểm tra đã thực hiện tại đây:** phân tích cú pháp Swift trên Linux, kiểm tra cấu trúc ZIP, so sánh các tệp dữ liệu bất biến. **Chưa biên dịch bằng Xcode hoặc thử trên iPhone**, nên không thể bảo đảm mọi hiệu ứng hiển thị và thao tác đều như dự kiến trước khi bạn build và kiểm thử.
