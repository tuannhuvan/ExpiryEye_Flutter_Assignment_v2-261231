# Danh mục công nghệ chuẩn (Tech Stack) - ExpiryEye

| Hạng mục | Công nghệ / Package đề xuất | Vai trò & Lý do lựa chọn |
| :--- | :--- | :--- |
| **Framework & Ngôn ngữ** | Flutter 3.38+ / Dart 3.11+ | Cross-platform native performance (60/120fps với Impeller), Material 3 UI. |
| **State Management & DI** | `flutter_riverpod` hoặc `provider` (^6.x) | Tách biệt hoàn toàn UI khỏi Business Logic, tiêm Repository dễ test. |
| **Camera & Hình ảnh** | `camera`, `image_picker` | Hỗ trợ luồng camera trực tiếp có khung ngắm + dự phòng chọn ảnh từ thư viện. |
| **Nhận diện văn bản (OCR)** | `google_mlkit_text_recognition` | Chạy on-device (offline), tốc độ nhanh, miễn phí, không phụ thuộc mạng. |
| **Lưu trữ cục bộ (Local DB)** | `drift` (hoặc `sqflite`) | Lưu trữ có cấu trúc cho `FoodItem` và `Reminder`, hỗ trợ lọc/truy vấn nhanh. |
| **Thông báo cục bộ** | `flutter_local_notifications`, `timezone` | Lên lịch nhắc nhở chính xác theo múi giờ thiết bị ngay cả khi tắt app. |
| **Tiện ích & Định danh** | `uuid`, `intl`, `path_provider` | Sinh UUID duy nhất, định dạng ngày `dd/MM/yyyy`, lưu ảnh vào sandbox app. |
| **Kiểm thử & Chất lượng** | `flutter_test`, `flutter_lints` | Unit test cho OCR Parser/Scoring Engine và Widget test cho luồng xác nhận. |
