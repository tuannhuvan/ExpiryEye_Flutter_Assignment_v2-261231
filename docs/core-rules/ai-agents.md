# Quy tắc dành cho AI Coding Agents

Khi hỗ trợ sinh mã, refactor hoặc viết test cho dự án **ExpiryEye**, AI Agent bắt buộc tuân thủ các quy tắc sau:

1. **Tôn trọng kiến trúc 3 tầng:**
   - Không viết câu lệnh SQL/Drift hoặc gọi trực tiếp `TextRecognizer` bên trong file Widget (`presentation/`).
   - Mọi tương tác dữ liệu từ UI phải đi qua Controller/Notifier (`application/`).

2. **An toàn vòng đời Flutter (Lifecycle Safety):**
   - Luôn kiểm tra `if (!context.mounted) return;` trước khi sử dụng `BuildContext` (như `Navigator.pop`, `ScaffoldMessenger`) sau các lời gọi `await`.
   - Mọi controller (`TextEditingController`, `ScrollController`, `CameraController`) khởi tạo trong `State` bắt buộc phải được giải phóng trong `dispose()`.

3. **Tối ưu hiệu năng UI:**
   - Ưu tiên dùng từ khóa `const` cho tất cả các widget tĩnh.
   - Tách widget con thành các class `StatelessWidget` riêng biệt thay vì viết các hàm `Widget _buildSomething()`.
   - Dùng `ListView.builder` hoặc `GridView.builder` cho danh sách thực phẩm; cấm dùng `ListView(children: ...)` với dữ liệu động.

4. **Xử lý Null Safety & Ngoại lệ:**
   - Tuyệt đối không dùng toán tử ép kiểu nguy hiểm `!` trừ khi đã kiểm tra null ngay trước đó.
   - Mọi thao tác đọc ảnh, chạy OCR và lưu DB phải được bọc trong `try-catch` và trả về trạng thái lỗi thân thiện cho UI.
