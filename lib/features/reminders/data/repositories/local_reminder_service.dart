import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/notification_service.dart';
import '../../../inventory/domain/entities/food_item.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/i_reminder_service.dart';
import '../models/reminder_dto.dart';

/// Triển khai `IReminderService` kết hợp bảng SQLite `reminders`
/// và hệ thống thông báo cục bộ `NotificationService`.
class LocalReminderService implements IReminderService {
  static const String _prefDaysBeforeKey = 'reminder_days_before';
  static const int defaultDaysBefore = 2;

  final AppDatabase _appDatabase;
  final NotificationService _notificationService;
  final Uuid _uuid;

  const LocalReminderService({
    required this._appDatabase,
    required this._notificationService,
    this._uuid = const Uuid(),
  });

  int _notificationIdForFood(String foodItemId) =>
      foodItemId.hashCode & 0x7FFFFFFF;

  @override
  Future<int> getReminderDaysBefore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_prefDaysBeforeKey) ?? defaultDaysBefore;
    } catch (_) {
      return defaultDaysBefore;
    }
  }

  @override
  Future<void> setReminderDaysBefore(int daysBefore) async {
    final safeDays = daysBefore.clamp(1, 14);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefDaysBeforeKey, safeDays);
    } catch (_) {
      // Bỏ qua lỗi lưu cấu hình trong môi trường không có SharedPreferences.
    }
  }

  @override
  Future<Reminder> scheduleReminder(FoodItem item, {int daysBefore = 2}) async {
    // Hủy lịch cũ của cùng món thực phẩm (tránh trùng lặp khi cập nhật)
    await cancelRemindersForFood(item.id);

    // BR-05: Mặc định nhắc trước `daysBefore` ngày vào lúc 08:00 sáng
    final targetDay = item.expiryDate.subtract(Duration(days: daysBefore));
    final notifyAt = DateTime(
      targetDay.year,
      targetDay.month,
      targetDay.day,
      8,
      0,
    );

    final reminder = Reminder(
      id: _uuid.v4(),
      foodItemId: item.id,
      notifyAt: notifyAt,
      sentAt: null,
    );

    final db = await _appDatabase.database;
    await db.insert(
      AppDatabase.tableReminders,
      ReminderDto.toMap(reminder),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Chỉ xin quyền & đặt lịch OS nếu món chưa tiêu thụ
    if (!item.isConsumed) {
      await _notificationService.requestPermissionIfNeeded();
      final formattedDate = DateFormat('dd/MM/yyyy').format(item.expiryDate);
      await _notificationService.scheduleExpiryNotification(
        notificationId: _notificationIdForFood(item.id),
        title: 'Sắp hết hạn: ${item.name}',
        body: 'Hạn sử dụng vào ngày $formattedDate. Hãy ưu tiên sử dụng sớm!',
        scheduledAt: notifyAt,
        foodItemId: item.id,
      );
    }

    return reminder;
  }

  @override
  Future<void> cancelRemindersForFood(String foodItemId) async {
    final db = await _appDatabase.database;
    await db.delete(
      AppDatabase.tableReminders,
      where: '${ReminderDto.colFoodItemId} = ?',
      whereArgs: [foodItemId],
    );
    await _notificationService.cancelNotification(
      _notificationIdForFood(foodItemId),
    );
  }

  @override
  Future<List<Reminder>> getAllReminders() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.tableReminders,
      orderBy: '${ReminderDto.colNotifyAt} ASC',
    );
    return rows.map(ReminderDto.fromMap).toList();
  }
}
