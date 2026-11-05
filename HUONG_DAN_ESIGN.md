> **Ban 1.4:** Xem file `CAP_NHAT_V1_4_ESIGN.md` de cap nhat tu ban truoc.

# Hướng dẫn tạo IPA và ký bằng ESign — chỉ có Windows, không cần Mac

## Tình trạng và điểm quan trọng

> Đang nâng cấp từ 1.0–1.2? Đọc `CAP_NHAT_V1_3_ESIGN.md` trước và sao lưu JSON trên iPhone.

- Đây là dự án mã nguồn **SwiftUI iOS 17+**, chưa phải IPA đã biên dịch.
- Bạn đang có ESign và một cặp chứng chỉ riêng `.p12` + `.mobileprovision`. **Không gửi chứng chỉ, mật khẩu hoặc UDID cho bất kỳ ai**; không đưa chứng chỉ vào repository GitHub.
- GitHub Actions dùng máy Mac của GitHub để biên dịch ra **IPA chưa ký**. Bạn tải IPA về iPhone, rồi tự ký bằng ESign.
- File IPA đích có tên `GhiChuMau-unsigned-ESign.ipa`. Sản phẩm từ workflow là tệp ZIP chứa file IPA này.

## Phần A — Đưa dự án lên GitHub bằng máy Windows

1. Giải nén gói dự án vào một thư mục trên Windows.
2. Cài [GitHub Desktop](https://desktop.github.com/) và đăng nhập GitHub. Nếu chưa có repo, dùng **File > Add local repository...**; khi được nhắc, chọn **Create a repository here**. Nếu không có tùy chọn, dùng **File > New repository...**, tạo repo, sau đó chép *toàn bộ nội dung* dự án vào thư mục repo đó (kể cả thư mục ẩn `.github`).
3. Commit toàn bộ file rồi chọn **Publish repository**. Nên để riêng tư (private).
4. Trên GitHub, ở **thư mục gốc** repo phải nhìn thấy `GhiChuMau.xcodeproj`, `GhiChuMau/` và `.github/workflows/build-ipa.yml`.

## Phần B — Biên dịch ra IPA chưa ký

1. Vào repo GitHub > tab **Actions** > workflow **Ghi Chu Mau - Xuat IPA cho ESign**.
2. Chọn **Run workflow**.
3. Mục `bundle_id`: mặc định `com.ghichumau.notes`. Giữ nguyên cho những lần cập nhật; hoặc nhập Bundle ID tương thích với provisioning profile của bạn. Không nhập dấu cách hoặc dấu gạch dưới.
4. Bấm **Run workflow**, sau đó mở lần chạy vừa tạo.
5. Khi job hiện dấu tích xanh, kéo xuống **Artifacts** và tải `GhiChuMau-unsigned-ESign-IPA.zip` (tên tải thực tế do GitHub hiển thị có thể lược đuôi `.zip`).
6. Giải nén ZIP lấy `GhiChuMau-unsigned-ESign.ipa`.

**Nếu build lỗi:** vào job **Build IPA chua ky cho iPhone arm64** > bước báo đỏ, sao chép đoạn lỗi Xcode. Không cần gửi chứng chỉ hay thông tin đăng nhập.

## Phần C — Ký và cài IPA bằng ESign trên iPhone

1. Chuyển `GhiChuMau-unsigned-ESign.ipa` sang app **Tệp (Files)** trên iPhone bằng iCloud Drive, AirDrop từ thiết bị phù hợp, hoặc chuyển qua dịch vụ bạn tin cậy.
2. Mở **ESign > File** > **Nhập** file IPA.
3. Chạm IPA > **Nhập vào thư viện ứng dụng (Import App Library)** (tên mục có thể khác theo bản ESign).
4. Qua tab **Apps/Ứng dụng**, chọn **Ghi Chú Màu** > **Ký / Signature**.
5. Chọn chứng chỉ đang có trong ESign: cặp `.p12` và `.mobileprovision` phải khớp nhau. Nếu cần, chọn Bundle ID tương thích với profile. Không thêm dylib lạ.
6. Bấm **Ký**, rồi **Cài đặt (Install)**.
7. Nếu iOS yêu cầu, hãy bật Developer Mode hoặc tin cậy cấu hình nhà phát triển qua **Cài đặt > Cài đặt chung > VPN & Quản lý thiết bị** theo nội dung trên máy.

## Lưu ý khi cập nhật và dùng lâu dài

- **Luôn giữ cùng Bundle ID và cùng Team ký** khi ký cập nhật. Đổi định danh có thể khiến iPhone coi đó là ứng dụng khác, làm dữ liệu ghi chú cũ không hiển thị ở bản mới.
- Nên xuất bản sao lưu trong ứng dụng trước khi cài lại/đổi chứng chỉ. **Đừng xóa app** khi chưa có bản sao lưu.
- Khả năng cài được phụ thuộc hạn chứng chỉ, thiết bị có nằm trong provisioning profile (nếu cần), Bundle ID và các entitlement hợp lệ. Có `.p12` + `.mobileprovision` không tự động bảo đảm ký được mọi ứng dụng.
- App bản 1.3 chưa có đồng bộ iCloud. Không dùng làm nơi lưu duy nhất của ghi chú quan trọng trước khi thử nghiệm kỹ trên thiết bị thật.
- Workflow chỉ sử dụng source và máy Mac của GitHub; nó **không** cần, không nhận, không lưu chứng chỉ của bạn.

## Tài liệu

- [Danh sách macOS runner của GitHub](https://github.com/actions/runner-images)
- [Trang trợ giúp GitHub Actions](https://docs.github.com/en/actions)
