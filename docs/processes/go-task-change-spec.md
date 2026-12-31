# Quy trình thay đổi đặc tả & Kiểm soát tác vụ (Change Spec Process)

Mọi thay đổi về chức năng, cấu trúc dữ liệu hoặc giao diện trong quá trình phát triển phải tuân theo quy trình 4 bước:

## 1. Đánh giá tác động (Impact Analysis)
Trước khi sửa code, xác định phạm vi ảnh hưởng:
- Có làm thay đổi bảng `food_items` hoặc `reminders` trong `database-schema.md` không?
- Có làm thay đổi tham số điều hướng trong `event-contract.md` không?
- Có ảnh hưởng đến 5 trạng thái UI bắt buộc trong `aq-rules.md` không?

## 2. Quy tắc cập nhật Database Schema
- Nếu thay đổi cột hoặc kiểu dữ liệu trong Drift/SQLite:
  1. Cập nhật tài liệu `docs/contracts/database-schema.md`.
  2. Tăng `schemaVersion` trong `AppDatabase` và viết logic `onUpgrade` (hoặc xóa cài lại app nếu đang ở giai đoạn dev local).

## 3. Quy tắc cập nhật Logic OCR
- Không sửa trực tiếp Regex theo cảm tính trên UI.
- Bắt buộc thêm test case tái hiện chuỗi đầu vào vào `test/domain/expiry_date_parser_test.dart` trước, sau đó mới chỉnh sửa `ExpiryDateParser` cho đến khi toàn bộ test xanh.

## 4. Checklist hoàn tất tác vụ (Definition of Done)
- [ ] Mã nguồn tuân thủ cấu trúc thư mục `codegraph.md`.
- [ ] Không có lỗi hoặc cảnh báo từ `flutter analyze`.
- [ ] Đã kiểm tra giao diện trên cả Light Mode và Dark Mode.
- [ ] Đã cập nhật tài liệu đặc tả tương ứng nếu có thay đổi luồng nghiệp vụ.
