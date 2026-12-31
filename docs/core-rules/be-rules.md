# Quy tắc xử lý dữ liệu & Dịch vụ cục bộ (Local Data & Services Rules)

## 1. Quản lý cơ sở dữ liệu cục bộ (SQLite / Drift)
- **Single Source of Truth:** Cơ sở dữ liệu cục bộ là nguồn dữ liệu chuẩn duy nhất. UI lắng nghe thay đổi thông qua `Stream` (ví dụ: `watchAllItems()`) để tự động cập nhật khi dữ liệu biến đổi.
- **Transaction toàn vẹn:** Thao tác lưu `FoodItem` mới kèm tạo `Reminder` phải được thực hiện trong một transaction; nếu lưu thất bại thì không lên lịch thông báo rác.
- **Lưu trữ tệp ảnh:** Ảnh chụp nhãn phải được copy từ thư mục cache tạm sang thư mục vĩnh viễn của ứng dụng (`getApplicationDocumentsDirectory()/food_images/`) trước khi lưu đường dẫn vào DB. Khi xóa `FoodItem`, phải xóa kèm tệp ảnh vật lý tương ứng để tránh đầy bộ nhớ.

## 2. Xử lý OCR & Tách ngày tháng (Pure Dart Logic)
- Tách biệt hoàn toàn `MlKitOcrService` (gọi plugin native lấy chuỗi văn bản thô) và `ExpiryDateParser` (thuật toán bóc tách ngày tháng).
- `ExpiryDateParser` phải là **Pure Dart class** (không phụ thuộc Flutter UI hay Plugin) để chạy Unit Test nhanh trên mọi môi trường CI/CD.
- Chuẩn hóa mọi định dạng ngày đọc được về đối tượng `DateTime` theo múi giờ địa phương (`00:00:00` của ngày hết hạn).

## 3. Lập lịch thông báo (Local Notifications)
- Sử dụng `zonedSchedule` kết hợp thư viện `timezone` để đảm bảo thông báo nổ đúng giờ địa phương.
- Nếu thời điểm nhắc nhở tính toán ra đã nằm trong quá khứ (ví dụ: thực phẩm hết hạn ngay hôm nay), kích hoạt thông báo nhắc ngay sau 5 giây thay vì bỏ qua hoặc gây lỗi schedule.
