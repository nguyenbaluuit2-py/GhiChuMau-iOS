# Unslop Anything — Báo cáo Treat / Redesign v1.5.0

**Nền tảng:** Native iOS SwiftUI, iOS 17+, iPhone 14 Pro Max theo ảnh cũ.
**Bằng chứng:** nguồn v1.4.8 ZIP, ảnh các màn hình từ những lượt trò chuyện trước, chart UI/UX dự án. Không có simulator/iPhone runtime trong môi trường này.
**Tác vụ đánh giá:** tạo/sửa ghi chú hoặc checklist; tìm và thao tác hàng loạt; xem Lịch và Cài đặt.
**Chế độ:** Treat, redesign toàn bộ thành phần UI theo yêu cầu đã được chấp thuận. Không đổi vị trí điều khiển quen thuộc.
**Mức độ:** Heavy về tính nhất quán và hệ thống giao diện; luồng và lưu dữ liệu giữ nguyên.

## Hướng thiết kế
1. Sản phẩm: ghi chú và checklist offline dành cho iPhone.
2. Cách dùng: ít bước, thao tác bằng tay, các nút cảm ứng >=44 pt.
3. Tính cách: gọn, rõ, thân thiện.
4. Điểm nổi bật: màu thẻ giúp phân biệt ghi chú, tiến độ checklist giúp nhận biết việc cần làm.
5. Dấu ấn: nền và icon cam + bộ màu pastel có chủ đích.

## Chẩn đoán trước sửa
- **Noticeable:** header, filter chip, popup row, nút công cụ và CTA dùng nhiều giá trị lề, font, radius riêng, khó đảm bảo đồng nhất khi cập nhật một màn.
- **Noticeable:** thẻ ghi chú và checklist hiển thị cùng kiểu preview nhưng phân biệt loại nội dung chưa đủ rõ ở lưới.
- **Noticeable:** phần mô tả dài trong Cài đặt chiếm nhiều hàng điều khiển của Form; nên dùng footer iOS.
- **Noticeable:** nền editor pastel cùng màu chữ mặc định có nguy cơ làm chữ kém tương phản ở chế độ tối; cần định nghĩa chữ tối trên pastel.
- **Minor:** metadata ở các màn dùng cỡ chữ khác nhau; popup row 47 pt trước sửa và icon button 44 pt.

## Điểm tham khảo trước redesign (ước lượng từ nguồn + ảnh cũ)
| Chiều | Điểm ước lượng | Cơ sở |
|---|---:|---|
| Luồng tác vụ | 3/4 | Có thể tạo/sửa, nhưng nhiều điều khiển lặp |
| Tính trung thực | 3/4 | Ngày giờ, trạng thái thật; không đủ kiểm tra runtime |
| Phù hợp iOS | ~3/4 | TabView, Form, Menu gốc SwiftUI |
| Trạng thái/nhập liệu | ~2/4 | Đã từng có lỗi keyboard/popup, chưa retest |
| Khả năng tiếp cận | ~2/4 | Có nhãn nhưng chưa kiểm VoiceOver/Dynamic Type |
| Bản sắc | 3/4 | Cam + thẻ pastel dễ nhận diện |
| Tổng ước lượng | ~16/24 | Không phải benchmark hay điểm đo sau khi sửa |

## Tác động mã nguồn
- Mới: `GhiChuMau/GCMDesignSystem.swift`.
- Sửa: `NotesHomeView.swift`, `NoteCardView.swift`, `NoteEditorView.swift`, `NotesCalendarView.swift`, `SettingsView.swift`, `ContentView.swift`, `GhiChuMau.xcodeproj/project.pbxproj`.
- Không thay đổi nghiệp vụ: `Models.swift`, `NotesStore.swift`, `Info.plist`, `.github/workflows/build-ipa.yml`.

## Sau sửa
- Một nguồn design tokens; các control có một thiết kế chung và vùng chạm tối thiểu 44 pt.
- Trạng thái trống Trang chủ/Lịch dùng chung thành phần.
- Thẻ note/checklist cùng bố cục, có nhãn loại + tỷ lệ hoàn thành checklist.
- Menu thao tác hàng loạt dùng một loại hàng lệnh đồng nhất và chiều cao được tính lại.
- Cài đặt dùng footer thay vì các hàng mô tả; không đổi nội dung sao lưu/khóa.
- Không thiết lập điểm mới khi chưa có ảnh và phép thử cùng điều kiện.

## Chưa kiểm tra được
- Không có Xcode/macOS simulator, nên **chưa type-check iOS SDK / build IPA / cài trên iPhone**.
- Chưa thử chế độ sáng/tối thực tế, kích thước chữ lớn nhất, VoiceOver, bàn phím, độ trễ popup hoặc scroll performance.
- Chưa chạy scanner upstream 37 quy tắc; báo cáo là kiểm tra mã nguồn thủ công theo Unslop Anything.

## QA cần làm trên iPhone
Tạo ghi chú, checklist, thao tác hàng loạt theo từng nút, thử popup cạnh mép, tìm kiếm, lịch, Cài đặt, khóa app, sao lưu/khôi phục; thử dark mode và chữ rất lớn. Sao lưu JSON trước và không gỡ app cũ trước khi cài đè.
