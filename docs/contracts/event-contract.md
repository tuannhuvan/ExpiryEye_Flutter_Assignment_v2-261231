# Hợp đồng Sự kiện nội bộ & Điều hướng (Event & Navigation Contract)

## 1. Hợp đồng tham số điều hướng (Named Routes Payload)
Tất cả các màn hình giao tiếp qua `AppRoutes` với kiểu dữ liệu truyền nhận được chuẩn hóa như sau:

| Route Name | Màn hình đích | Kiểu `arguments` đầu vào | Ý nghĩa |
| :--- | :--- | :--- | :--- |
| `/` | `HomePage` | `null` | Màn hình chính (Dashboard). |
| `/scan` | `ScannerPage` | `null` | Mở camera quét nhãn hoặc chọn ảnh. |
| `/confirm` | `OcrConfirmPage` | `OcrDraftResult` (Bắt buộc) | Chứa `photoPath`, dữ liệu OCR bóc tách sẵn và `confidence`. |
| `/inventory` | `InventoryPage` | `ExpiryStatus?` (Tùy chọn) | Mở kho và tự động kích hoạt bộ lọc trạng thái tương ứng. |
| `/detail` | `FoodDetailPage` | `String` (Bắt buộc - `foodItemId`) | ID thực phẩm cần xem chi tiết (cũng dùng khi bấm từ Notification). |
| `/notifications` | `NotificationsPage` | `null` | Danh sách lịch nhắc và cài đặt số ngày báo trước. |

## 2. Luồng sự kiện nghiệp vụ (Domain Events)
1. **`ImageCapturedEvent(String imagePath)`**: Phát ra từ `ScannerPage` $\rightarrow$ kích hoạt `OcrService.scanImage()` $\rightarrow$ điều hướng sang `/confirm` với `OcrDraftResult`.
2. **`FoodSavedEvent(FoodItem item)`**: Phát ra khi người dùng bấm "Lưu" tại `OcrConfirmPage` $\rightarrow$ ghi DB $\rightarrow$ gọi `ReminderService.scheduleReminder(item)` $\rightarrow$ hiển thị SnackBar xác nhận và quay về `/`.
3. **`FoodConsumedEvent(String foodItemId)`**: Phát ra khi người dùng bấm "Đã dùng" tại `FoodDetailPage` hoặc vuốt nhanh trên danh sách $\rightarrow$ cập nhật `status = consumed` $\rightarrow$ gọi `ReminderService.cancelRemindersForFood(foodItemId)`.
4. **`NotificationTappedEvent(String payload)`**: Phát ra từ `flutter_local_notifications` khi người dùng chạm vào thông báo hệ thống $\rightarrow$ phân tích `payload` lấy `foodItemId` $\rightarrow$ điều hướng thẳng tới `/detail`.
