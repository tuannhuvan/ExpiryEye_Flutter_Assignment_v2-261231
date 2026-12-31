import '../../../inventory/domain/entities/food_item.dart';
import '../entities/reminder.dart';

/// Hợp đồng Nhắc nhở tại tầng Domain (`docs/contracts/api-contract.md`).
abstract interface class IReminderService {
  /// Lên lịch nhắc nhở trước hạn cho một thực phẩm.
  Future<Reminder> scheduleReminder(FoodItem item, {int daysBefore = 2});

  /// Hủy toàn bộ lịch nhắc của một thực phẩm.
  Future<void> cancelRemindersForFood(String foodItemId);

  /// Lấy danh sách các nhắc nhở đã lên lịch / đã gửi.
  Future<List<Reminder>> getAllReminders();

  /// Đọc số ngày nhắc trước đang cấu hình (mặc định 2 ngày theo BR-05).
  Future<int> getReminderDaysBefore();

  /// Lưu số ngày nhắc trước (ví dụ: 1, 2, 3, 5 ngày).
  Future<void> setReminderDaysBefore(int daysBefore);
}
