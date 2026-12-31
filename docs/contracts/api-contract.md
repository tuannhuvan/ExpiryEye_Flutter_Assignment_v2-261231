# Hợp đồng giao tiếp Repository & Dịch vụ (Interface Contracts)

Tài liệu định nghĩa các Interface chuẩn tại tầng `domain` để kết nối giữa `application` (State) và `data` (Local DB / Services).

## 1. Hợp đồng Kho thực phẩm (`IFoodRepository`)
```dart
abstract interface class IFoodRepository {
  /// Lắng nghe danh sách thực phẩm theo thời gian thực (sắp xếp theo HSD tăng dần)
  Stream<List<FoodItem>> watchFoods({
    ExpiryStatus? filterStatus,
    String? searchQuery,
  });

  /// Lấy chi tiết một thực phẩm theo ID
  Future<FoodItem?> getFoodById(String id);

  /// Thêm mới hoặc cập nhật thông tin thực phẩm
  Future<void> saveFood(FoodItem item);

  /// Đánh dấu thực phẩm đã sử dụng xong
  Future<void> markAsConsumed(String id);

  /// Xóa thực phẩm khỏi kho (bao gồm dọn dẹp ảnh cục bộ)
  Future<void> deleteFood(String id);

  /// Lấy số lượng thống kê cho Dashboard (Còn hạn, Sắp hết hạn, Hết hạn)
  Future<InventorySummary> getSummary();
}
```

## 2. Hợp đồng Nhận diện nhãn (`IOcrService`)
```dart
abstract interface class IOcrService {
  /// Quét văn bản từ đường dẫn ảnh cục bộ và trả về bản nháp đã phân tích
  Future<OcrDraftResult> scanImage(String imagePath);

  /// Giải phóng tài nguyên native recognizer
  Future<void> dispose();
}
```

## 3. Hợp đồng Nhắc nhở (`IReminderService`)
```dart
abstract interface class IReminderService {
  /// Lên lịch nhắc nhở trước hạn cho một thực phẩm
  Future<Reminder> scheduleReminder(FoodItem item, {int daysBefore = 2});

  /// Hủy toàn bộ lịch nhắc của một thực phẩm
  Future<void> cancelRemindersForFood(String foodItemId);

  /// Lấy danh sách các nhắc nhở đã lên lịch / đã gửi
  Future<List<Reminder>> getAllReminders();
}
```
