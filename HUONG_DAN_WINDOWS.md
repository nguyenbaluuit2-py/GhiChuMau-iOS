# Cài Ghi Chú Màu lên iPhone bằng Windows (không cần Mac)

**Cơ chế:** GitHub Actions dùng máy Mac ảo để biên dịch mã SwiftUI ra `GhiChuMau-unsigned.ipa`. Sau đó Sideloadly chạy trên **Windows** ký file này bằng Apple ID của bạn và cài lên iPhone. Bạn không cần mua Mac hay đăng ký Apple Developer trả phí để thử nghiệm trên điện thoại cá nhân.

**Trạng thái:** Trong bộ ZIP này đã có workflow GitHub Actions. Chưa có file `.ipa` sẵn và chưa kiểm thử biên dịch trong máy Mac ảo. Nếu workflow báo lỗi, mở log ở bước "Bien dich" để lấy lỗi Xcode. Đừng gửi mật khẩu Apple ID vào GitHub hoặc vào chat.

## 1. Tạo tài khoản và chuẩn bị GitHub Desktop trên Windows

1. Tạo/đăng nhập GitHub: https://github.com/ (tài khoản miễn phí dùng được).
2. Tải GitHub Desktop từ https://desktop.github.com/ và đăng nhập.
3. Giải nén file ZIP, mở thư mục **GhiChuMau_iOS_Windows**. Bên trong phải có `GhiChuMau.xcodeproj`, thư mục `GhiChuMau`, tệp `README.md` và thư mục ẩn `.github` (mặc định Windows có thể ẩn tên bắt đầu bằng dấu chấm trong một số giao diện).
4. Trong GitHub Desktop, chọn **File > Add local repository... > Choose...** và chọn thư mục `GhiChuMau_iOS_Windows`. Khi được nhắc thư mục chưa là Git repo, bấm **create a repository here** (nếu GitHub Desktop của bạn không hiện nút này, chọn **File > New repository...**, tên `GhiChuMau-iOS`, rồi chép toàn bộ *nội dung* thư mục đã giải nén vào thư mục repo vừa tạo, gồm `.github`).
5. Tại tab **Changes**, viết commit summary `Add Ghi Chu Mau iOS source and IPA workflow`, bấm **Commit to main**; sau đó **Publish repository**. Nên chọn **Keep this code private**. Nếu repo private, thời gian chạy máy Mac ảo có thể tính theo hạn mức Actions của tài khoản GitHub.

**Quan trọng:** trên GitHub, tại gốc repo phải thấy `GhiChuMau.xcodeproj` và `.github/workflows/build-ipa.yml`. Nếu bạn thấy chúng nằm dưới một thư mục cấp dưới, workflow sẽ không chạy đúng.

## 2. Tạo file IPA trên GitHub

1. Mở repository GitHub bạn vừa đăng lên trong trình duyệt.
2. Chọn tab **Actions** → workflow **Tao IPA iPhone (khong can Mac)**.
3. Chọn **Run workflow** → nhánh **main** → **Run workflow**.
4. Khi workflow hoàn thành, bấm vào lần chạy đó → phần **Artifacts** → tải `GhiChuMau-iPhone-unsigned-IPA`.
5. Giải nén file ZIP vừa tải từ Artifacts, bạn sẽ thấy `GhiChuMau-unsigned.ipa`.

Nếu workflow lỗi đỏ: chọn lần chạy → job **Bien dich SwiftUI va dong goi IPA** → bước lỗi. Sao chép thông báo lỗi và gửi lại để chỉnh source. Đừng dùng file `.ipa` từ nguồn không tin cậy.

## 3. Cài bằng Sideloadly trên Windows

1. Truy cập trang chính thức: https://sideloadly.io/ để tải Sideloadly cho Windows. Theo hướng dẫn của Sideloadly, có thể cần bản iTunes và iCloud **tải từ website Apple**, không phải bản Microsoft Store, để kết nối với iPhone.
2. Dùng cáp kết nối iPhone với Windows, mở khóa iPhone và bấm **Tin cậy (Trust)** nếu được hỏi.
3. Mở Sideloadly, kiểm tra đã nhận iPhone, kéo `GhiChuMau-unsigned.ipa` vào cửa sổ.
4. Nhập Apple ID trong Sideloadly để ký ứng dụng; bấm **Start** và hoàn thành xác thực hai yếu tố nếu được yêu cầu. **Chỉ nhập Apple ID trong phần mềm bạn chọn cài từ nguồn chính thức; không đưa cho người khác.**
5. Trên iPhone, nếu cần bật **Cài đặt > Quyền riêng tư & Bảo mật > Chế độ nhà phát triển (Developer Mode)**, hãy bật theo hướng dẫn của iOS.
6. Trên iPhone, vào **Cài đặt > Cài đặt chung > VPN & Quản lý thiết bị (VPN & Device Management)** → tin cậy hồ sơ nhà phát triển gắn với Apple ID của bạn (nếu được hỏi).
7. Mở **Ghi Chú Màu** trên màn hình chính.

## 4. Hạn chế phải biết

- **Miễn phí nhưng cần gia hạn:** Apple ID miễn phí thường chỉ ký ứng dụng trong **7 ngày**. Bạn cần ký/cài lại bằng Sideloadly; thiết lập tính năng auto-refresh của công cụ nếu phù hợp.
- Khi cài lại, nên giữ **cùng Apple ID và bundle identifier** để tăng khả năng giữ dữ liệu. Tránh xóa ứng dụng vì sẽ mất dữ liệu offline nếu không sao lưu.
- Đây là bản thử nghiệm cá nhân, **không phải** phát hành qua App Store, và chưa được kiểm thử đầy đủ trên iPhone thật.
- Xcode/SwiftUI **không thể biên dịch iOS native ngay trên Windows**. GitHub Actions giải quyết khâu build nhờ dùng máy Mac chạy trên đám mây.
- Nếu sau này muốn TestFlight/App Store hoặc phân phối ổn định hơn, cần cấu hình ký số và chương trình Apple Developer theo quy định của Apple.

## Trang tham khảo

- GitHub macOS runners: https://docs.github.com/en/actions/reference/runners/github-hosted-runners
- Sideloadly: https://sideloadly.io/faq
