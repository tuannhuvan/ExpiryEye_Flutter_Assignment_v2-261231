# Quy tắc nghiệp vụ cốt lõi (Business Analysis Rules)

## BR-01: Trải nghiệm Camera-First & Không rào cản tài khoản
- Điểm vào hành động chính của ứng dụng là chức năng **Quét nhãn thực phẩm**.
- Người dùng được sử dụng toàn bộ tính năng cốt lõi (quét, lưu kho, nhận thông báo) ngay lập tức trên thiết bị cục bộ mà **không bắt buộc đăng ký hay đăng nhập tài khoản**.

## BR-02: Xác nhận con người trước khi lưu (Human-in-the-Loop OCR)
- Kết quả trích xuất từ AI/OCR chỉ có giá trị là **bản nháp (Draft)**.
- Ứng dụng bắt buộc hiển thị màn hình **Xác nhận OCR** để người dùng rà soát và chỉnh sửa nhanh trước khi ghi chính thức vào cơ sở dữ liệu.

## BR-03: Cấm tự đoán mò hạn sử dụng khi nhãn không rõ
- Khi ảnh bị mờ, lóa sáng hoặc bao bì không chứa thông tin ngày tháng hợp lệ (`ocrConfidence < ngưỡng an toàn`), hệ thống **không được phép tự điền bừa một ngày mặc định** làm hạn sử dụng.
- Hệ thống phải để trống trường HSD, đánh dấu cảnh báo trực quan và yêu cầu người dùng chọn ngày thủ công qua DatePicker.

## BR-04: Phân biệt chính xác các loại mốc thời gian trên bao bì
- Hệ thống phải phân biệt được 4 khái niệm:
  1. **NSX / MFG (Ngày sản xuất):** Loại bỏ, không dùng làm hạn sử dụng.
  2. **HSD / EXP / Use by (Hạn sử dụng):** Mốc bắt buộc không được dùng sau ngày này.
  3. **Best before (Sử dụng tốt nhất trước ngày):** Dùng làm mốc cảnh báo chất lượng.
  4. **Hạn sau khi mở nắp (PAO - ví dụ: 3M, 7 ngày sau mở nắp):** Cho phép người dùng kích hoạt tính lại HSD kể từ ngày mở nắp thực phẩm.

## BR-05: Vòng đời nhắc nhở gắn liền trạng thái thực phẩm
- Ngay khi một `FoodItem` được lưu với trạng thái còn hạn, hệ thống tự động tạo bản ghi `Reminder` theo cấu hình nhắc trước (mặc định: trước 2 ngày vào lúc 08:00 sáng).
- Khi `FoodItem` chuyển sang trạng thái `consumed` (Đã dùng) hoặc bị xóa, mọi `Reminder` chưa gửi của món đó phải bị hủy bỏ ngay lập tức.
