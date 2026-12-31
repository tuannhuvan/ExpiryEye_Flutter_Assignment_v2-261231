/// Thực thể bất biến đại diện cho một lịch nhắc nhở hạn sử dụng.
class Reminder {
  final String id;
  final String foodItemId;
  final DateTime notifyAt;
  final DateTime? sentAt;

  const Reminder({
    required this.id,
    required this.foodItemId,
    required this.notifyAt,
    this.sentAt,
  });

  bool get isSent => sentAt != null;

  Reminder copyWith({
    String? id,
    String? foodItemId,
    DateTime? notifyAt,
    DateTime? sentAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      foodItemId: foodItemId ?? this.foodItemId,
      notifyAt: notifyAt ?? this.notifyAt,
      sentAt: sentAt ?? this.sentAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Reminder &&
        other.id == id &&
        other.foodItemId == foodItemId &&
        other.notifyAt == notifyAt &&
        other.sentAt == sentAt;
  }

  @override
  int get hashCode => Object.hash(id, foodItemId, notifyAt, sentAt);
}
