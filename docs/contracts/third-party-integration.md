# Quy cách tích hợp thư viện bên thứ ba (Third-Party Integrations)

## 1. Google ML Kit Text Recognition (`google_mlkit_text_recognition`)
- **Khởi tạo & Đóng tài nguyên:** Sử dụng `TextRecognizer(script: TextRecognitionScript.latin)`. Bắt buộc gọi `await textRecognizer.close()` trong hàm `dispose()` của service để tránh rò rỉ bộ nhớ C++ native.
- **Đầu vào:** Tạo `InputImage.fromFilePath(imagePath)`.
- **Xử lý kết quả:** Duyệt qua cấu trúc phân cấp `RecognizedText` $\rightarrow$ `TextBlock` $\rightarrow$ `TextLine` để giữ nguyên ngữ cảnh từng dòng (giúp nhận diện chính xác cụm từ cùng dòng như `"HSD: 18/05/2026"`).

## 2. Camera & Thư viện ảnh (`camera`, `image_picker`)
- **Quản lý vòng đời Camera:** Lắng nghe `WidgetsBindingObserver`. Khi `AppLifecycleState.inactive` xảy ra, phải gọi `cameraController.dispose()`; khi `resumed`, khởi tạo lại controller.
- **Fallback mượt mà:** Tích hợp `ImagePicker().pickImage(source: ImageSource.gallery)` ngay trên giao diện Camera để người dùng có thể chọn ảnh nhãn có sẵn hoặc test dễ dàng trên Emulator.

## 3. Thông báo cục bộ (`flutter_local_notifications`)
- **Khởi tạo Android Channel:**
  - `id`: `'expiry_reminders_channel'`
  - `name`: `'Nhắc nhở hạn sử dụng thực phẩm'`
  - `importance`: `Importance.high`, `priority`: `Priority.high`
- **Deep-linking khi nhấn thông báo:** Đăng ký callback `onDidReceiveNotificationResponse` ngay lúc khởi động app trong `main.dart` (sử dụng `GlobalKey<NavigatorState>`) để mở thẳng trang `FoodDetailPage` ngay cả khi ứng dụng đang chạy nền hoặc vừa mở từ trạng thái tắt hoàn toàn.
