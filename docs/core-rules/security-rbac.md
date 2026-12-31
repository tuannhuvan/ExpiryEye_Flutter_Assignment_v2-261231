# Quy tắc Bảo mật & Quyền riêng tư (Security & Privacy Rules)

## 1. Nguyên tắc Local-First Privacy
- **Không thu thập dữ liệu trái phép:** Toàn bộ hình ảnh thực phẩm, danh sách tồn kho và lịch sử tiêu dùng được lưu trữ cục bộ trên thiết bị người dùng.
- **Xử lý AI/OCR trên thiết bị:** Ưu tiên sử dụng Google ML Kit on-device để hình ảnh thực phẩm không cần gửi qua mạng internet. Nếu người dùng bật tính năng mở rộng Cloud AI/LLM (tùy chọn), ứng dụng phải hiển thị thông báo xin phép rõ ràng trước khi gửi dữ liệu.

## 2. Quản lý quyền hệ thống (Just-in-Time Permissions)
- **Không xin quyền ồ ạt khi mở app:** Chỉ yêu cầu quyền `Camera` khi người dùng nhấn nút Quét và quyền `Notifications` khi người dùng lưu món thực phẩm đầu tiên hoặc vào mục Cài đặt nhắc nhở.
- **Xử lý từ chối quyền an toàn:** Nếu người dùng từ chối vĩnh viễn quyền Camera, không để màn hình đen hoặc treo ứng dụng; hiển thị giao diện hướng dẫn mở Cài đặt kèm nút chuyển sang dùng Thư viện ảnh.

## 3. Bảo vệ toàn vẹn dữ liệu & Điều hướng
- **Sanitize đường dẫn tệp:** Chỉ đọc/ghi ảnh trong thư mục sandbox do `path_provider` cấp (`getApplicationDocumentsDirectory()`).
- **An toàn tham số điều hướng (Route Arguments):** Khi nhận `arguments` qua `ModalRoute.of(context)?.settings.arguments`, luôn kiểm tra kiểu dữ liệu (`if (args is String)`) thay vì ép kiểu trực tiếp `as String` để tránh crash runtime nếu route bị gọi sai tham số.
