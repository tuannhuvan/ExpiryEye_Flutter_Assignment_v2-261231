# Hướng dẫn cài đặt môi trường phát triển (Environment Setup)

## 1. Yêu cầu phiên bản công cụ
- **Flutter SDK:** 3.38+ (Kênh `stable`, bật sẵn Impeller renderer).
- **Dart SDK:** 3.11+ (Hỗ trợ Sound Null Safety).
- **IDE:** IntelliJ IDEA (Community/Ultimate) hoặc VS Code cài đặt đầy đủ plugin **Flutter** và **Dart**.
- **Thiết bị kiểm thử:** Thiết bị thật Android/iOS (khuyến nghị để test Camera & OCR trực tiếp) hoặc Emulator có hỗ trợ Virtual Scene Camera.

## 2. Cấu hình nền tảng bắt buộc (Platform Config)
Do ứng dụng sử dụng Camera, ML Kit OCR và Local Notifications, cần cấu hình:

### Android (`android/app/build.gradle`)
- `minSdkVersion`: tối thiểu **21** (bắt buộc cho `camera` và `google_mlkit_text_recognition`).
- `compileSdkVersion`: **34** trở lên.
- Quyền trong `android/app/src/main/AndroidManifest.xml`:
  - `<uses-permission android:name="android.permission.CAMERA" />`
  - `<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />`
  - `<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />`

### iOS (`ios/Runner/Info.plist`)
- Minimum iOS Deployment Target: **13.0** trở lên (yêu cầu của Google ML Kit).
- Bổ sung mô tả quyền:
  - `NSCameraUsageDescription`: "ExpiryEye cần quyền truy cập camera để quét nhãn và hạn sử dụng thực phẩm."
  - `NSPhotoLibraryUsageDescription`: "ExpiryEye cần quyền truy cập thư viện ảnh để đọc nhãn thực phẩm từ ảnh có sẵn."

## 3. Quy trình kiểm tra môi trường
```bash
# 1. Kiểm tra trạng thái SDK và thiết bị kết nối
flutter doctor -v

# 2. Chấp nhận Android SDK licenses (nếu báo vàng)
flutter doctor --android-licenses

# 3. Cài đặt dependencies của dự án
flutter pub get

# 4. Chạy phân tích tĩnh trước khi code
flutter analyze
```
