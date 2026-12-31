# Kế hoạch triển khai & Mốc nghiệm thu (Delivery Plan)

Lộ trình phát triển đồ án cá nhân **ExpiryEye** gồm 6 giai đoạn bám sát kiến trúc Flutter từ Layout đến Responsive:

## Giai đoạn 1: Khởi tạo nền tảng & Design System
- Khởi tạo dự án Flutter (`flutter create expiry_eye`), cấu hình `analysis_options.yaml` nghiêm ngặt.
- Khai báo `AppRoutes`, `AppTokens` (spacing, radius, color palette) và `AppTheme` (Light/Dark Material 3).
- Thiết lập cây Dependency Injection gốc (`MultiProvider` hoặc `ProviderScope`) tại `main.dart`.

## Giai đoạn 2: Dựng khung UI 6 màn hình (Single & Multi-child Layouts)
- Lắp ghép giao diện tĩnh với dữ liệu mẫu nhất quán (không dùng chữ giả Lorem Ipsum).
- Tách nhỏ các thành phần tái sử dụng (`_StatCard`, `_FoodItemCard`, `_EmptyStateView`).
- Đảm bảo thanh điều hướng dưới cùng có nút Camera/Quét nổi bật ở trung tâm.

## Giai đoạn 3: Tầng dữ liệu cục bộ & Domain Logic
- Xây dựng model `FoodItem`, `Reminder` và các enum trạng thái (`fresh`, `expiringSoon`, `expired`, `consumed`).
- Triển khai cơ sở dữ liệu cục bộ (SQLite/Drift) và `FoodRepository` với đầy đủ thao tác CRUD.
- Viết Unit Test cho logic tính số ngày còn lại và phân loại trạng thái hạn dùng.

## Giai đoạn 4: Tích hợp Camera-First & AI/OCR Parser
- Tích hợp `camera` và `image_picker` (chụp mới hoặc chọn ảnh từ thư viện).
- Tích hợp `google_mlkit_text_recognition` để trích xuất văn bản trên bao bì.
- Xây dựng `ExpiryDateParser` phân biệt NSX, HSD, Best-before và tính điểm tin cậy (`ocrConfidence`).

## Giai đoạn 5: Kết nối State Management & Nhắc nhở thông minh
- Nối luồng hoàn chỉnh: Chụp ảnh $\rightarrow$ OCR $\rightarrow$ Xác nhận 1 chạm $\rightarrow$ Lưu DB $\rightarrow$ Cập nhật Trang chủ & Kho.
- Tích hợp `flutter_local_notifications` tự động lên lịch nhắc trước hạn khi lưu thực phẩm và hủy lịch khi đánh dấu đã dùng.

## Giai đoạn 6: Responsive, Xử lý ngoại lệ & Đóng gói nghiệm thu
- Tối ưu bố cục đa kích thước màn hình bằng `LayoutBuilder` và `OrientationBuilder` (chuyển ListView sang GridView khi xoay ngang/tablet).
- Kiểm thử đủ 4 luồng ngoại lệ: ảnh mờ, thiếu thông tin ngày, ngày không hợp lệ, từ chối quyền Camera.
- Hoàn thiện `README.md`, chụp ảnh màn hình và quay video demo luồng chính.
