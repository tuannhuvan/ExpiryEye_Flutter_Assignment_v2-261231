# ExpiryEye - Tủ lạnh thông minh giảm lãng phí thực phẩm

Ứng dụng di động phát triển bằng **Flutter & Dart** theo hướng tiếp cận **Camera-first** và **Local-First**, giúp người dùng quét nhãn thực phẩm bằng camera, tự động nhận diện tên và hạn sử dụng qua Google ML Kit on-device, quản lý tồn kho và nhận thông báo nhắc nhở trước khi thực phẩm hết hạn.

## 1. Tính năng chính (MVP - 6 màn hình)
1. **Trang chủ (`HomePage`):** Thống kê trực quan (Sắp hết hạn, Còn dùng tốt, Hết hạn), danh sách ưu tiên theo ngày gần nhất, chuyển đổi Light/Dark Mode và nút **Quét nhãn** nổi bật ở trung tâm.
2. **Camera quét (`ScannerPage`):** Khung ngắm trực quan, bật/tắt flash, chọn ảnh từ thư viện, nhập thủ công và xử lý từ chối quyền Camera an toàn (Just-in-Time permissions).
3. **Xác nhận OCR (`OcrConfirmPage`):** Cơ chế Human-in-the-Loop, sửa 1 chạm (+3 ngày, +7 ngày, +1 tháng, Hạn sau mở nắp PAO, tăng/giảm số lượng, chọn kho bảo quản). Tuân thủ **BR-03**: không tự đoán mò HSD khi ảnh mờ/không đọc được ngày.
4. **Kho thực phẩm (`InventoryPage`):** Tìm kiếm theo tên/nơi bảo quản, lọc trạng thái (`ChoiceChip`), giao diện Responsive tự động chuyển đổi giữa `ListView` (`< 600dp`) và `GridView` (`>= 600dp`).
5. **Chi tiết thực phẩm (`FoodDetailPage`):** Xem ảnh nhãn, đếm ngược hạn sử dụng, độ tin cậy OCR, thao tác **Đánh dấu đã dùng** (tự hủy lịch nhắc) và **Xóa thực phẩm** (dọn kèm ảnh sandbox).
6. **Thông báo (`NotificationsPage`):** Cấu hình mốc nhắc trước hạn (1, 2, 3, 5 ngày lúc 08:00), danh sách lịch nhắc và điều hướng thẳng vào chi tiết món khi chạm.

## 2. Kiến trúc & Công nghệ
- **Kiến trúc:** 3 tầng Feature-First (`presentation` → `application` → `domain` ← `data`) theo `docs/architecture/codegraph.md`.
- **State Management & DI:** `flutter_riverpod` (v3).
- **Local Database:** `sqflite` (`PRAGMA foreign_keys = ON`, `ON DELETE CASCADE`, Indexes chuẩn hóa theo `docs/contracts/database-schema.md`).
- **Camera & OCR:** `camera`, `image_picker`, `google_mlkit_text_recognition` + Pure Dart `ExpiryDateParser`.
- **Thông báo cục bộ:** `flutter_local_notifications`, `timezone`.

## 3. Hướng dẫn cài đặt & Chạy dự án
```bash
# Bước 1: Kiểm tra môi trường Flutter (yêu cầu Flutter 3.38+ / Dart 3.11+)
flutter doctor

# Bước 2: Tải các thư viện phụ thuộc
flutter pub get

# Bước 3: Kiểm tra phân tích tĩnh (0 errors, 0 warnings)
flutter analyze

# Bước 4: Chạy toàn bộ Unit Test, SQLite DB Test & Widget Test
flutter test

# Bước 5: Khởi chạy ứng dụng trên thiết bị thật hoặc Emulator
flutter run
```

## 4. Tài liệu kiến trúc (`docs/`)
Toàn bộ tài liệu đặc tả, quy tắc code clean, bảo mật, UI/UX và thuật toán OCR nằm trong thư mục `docs/`:
- `docs/architecture/`: Kiến trúc 3 tầng, sơ đồ phụ thuộc, lộ trình 6 giai đoạn, cấu hình môi trường & tech stack.
- `docs/core-rules/`: Quy tắc cho AI Agents, QA, BA, Local Data, DevOps, Flutter UI và Bảo mật.
- `docs/contracts/`: Interface Repository, Database Schema, Event/Navigation và tích hợp thư viện bên thứ ba.
- `docs/domain/`: Domain Models, Glossary và Thuật toán chấm điểm OCR.
- `docs/processes/`: Feedback Loop, Change Spec và Prompt Library.
