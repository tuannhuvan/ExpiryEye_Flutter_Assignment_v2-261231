# Quy trình Vòng lặp cải tiến thực tế (Feedback & Calibration Loop)

Do bao bì thực phẩm tại Việt Nam rất đa dạng (in phun date dot-matrix mờ, in dập nổi không màu, viết tắt NSX/HSD nhiều kiểu), dự án áp dụng vòng lặp hiệu chỉnh 3 bước:

## 1. Thu thập bộ dữ liệu kiểm thử thực tế (Golden Dataset)
- Chụp tối thiểu **15 mẫu bao bì thực tế** thuộc 4 nhóm:
  1. Sữa tươi / Sữa chua (in phun date trên nắp/cạnh hộp).
  2. Thịt / Rau củ đóng khay siêu thị (tem cân điện tử có in `Đóng gói` và `HSD`).
  3. Đồ hộp / Gia vị (in `NSX` và `HSD` liền nhau trên 1 dòng).
  4. Thực phẩm nhập khẩu (in `BB`, `BEST BEFORE`, `EXP` theo chuẩn Mỹ `MM/DD/YYYY` hoặc châu Âu `DD/MM/YYYY`).

## 2. Đo lường & Ghi nhận lỗi OCR
- Chạy chuỗi `rawText` trích xuất từ 15 ảnh mẫu qua `ExpiryDateParser`.
- Phân loại lỗi thành 3 nhóm:
  - *Lỗi nhận diện ký tự (OCR Misread):* Ví dụ số `8` đọc nhầm thành `B`, dấu `/` đọc nhầm thành `1`.
  - *Lỗi bắt nhầm ngày (False Positive):* Lấy nhầm `NSX` hoặc số hotline/mã vạch làm ngày hết hạn.
  - *Lỗi thiếu định dạng (Missing Pattern):* Các mẫu viết tắt mới chưa có trong Regex.

## 3. Cập nhật luật & Hồi quy (Regression Test)
- Lưu chuỗi `rawText` của các ca lỗi vào tệp `test/fixtures/ocr_samples.dart`.
- Bổ sung quy tắc sửa lỗi vào `ExpiryDateParser` (`scoring-engine.md`).
- Chạy `flutter test` để đảm bảo sửa được ca mới mà không làm hỏng kết quả của các mẫu đã chạy đúng trước đó.
