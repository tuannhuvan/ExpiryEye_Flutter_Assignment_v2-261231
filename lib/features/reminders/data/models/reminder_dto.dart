import '../../domain/entities/reminder.dart';

/// DTO ánh xạ giữa bảng SQLite `reminders` và thực thể `Reminder`.
/// Tuân thủ `docs/contracts/database-schema.md`.
abstract final class ReminderDto {
  static const String colId = 'id';
  static const String colFoodItemId = 'food_item_id';
  static const String colNotifyAt = 'notify_at';
  static const String colSentAt = 'sent_at';

  static Map<String, Object?> toMap(Reminder reminder) {
    return {
      colId: reminder.id,
      colFoodItemId: reminder.foodItemId,
      colNotifyAt: reminder.notifyAt.millisecondsSinceEpoch,
      colSentAt: reminder.sentAt?.millisecondsSinceEpoch,
    };
  }

  static Reminder fromMap(Map<String, Object?> map) {
    final notifyMillis = (map[colNotifyAt] as num).toInt();
    final sentMillis = (map[colSentAt] as num?)?.toInt();

    return Reminder(
      id: map[colId] as String,
      foodItemId: map[colFoodItemId] as String,
      notifyAt: DateTime.fromMillisecondsSinceEpoch(notifyMillis),
      sentAt: sentMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(sentMillis)
          : null,
    );
  }
}
