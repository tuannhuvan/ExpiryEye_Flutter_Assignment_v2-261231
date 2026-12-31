import 'package:expiry_eye/features/inventory/domain/entities/food_enums.dart';
import 'package:expiry_eye/features/inventory/domain/entities/food_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 5, 12, 14, 30);

  FoodItem buildItem({
    required DateTime expiryDate,
    bool isConsumed = false,
  }) {
    return FoodItem(
      id: 'item-1',
      name: 'Sữa tươi',
      expiryDate: expiryDate,
      createdAt: DateTime(2026, 5, 10),
      isConsumed: isConsumed,
    );
  }

  group('FoodItem - daysRemaining & computeStatus', () {
    test('tính đúng số ngày còn lại không phụ thuộc giờ trong ngày', () {
      final item = buildItem(expiryDate: DateTime(2026, 5, 15, 0, 0));
      expect(item.daysRemaining(today), 3);
    });

    test('trạng thái fresh khi số ngày còn lại > ngưỡng cảnh báo (3 ngày)', () {
      final item = buildItem(expiryDate: DateTime(2026, 5, 16));
      expect(item.computeStatus(referenceDate: today), ExpiryStatus.fresh);
    });

    test('trạng thái expiringSoon khi còn từ 0 đến 3 ngày', () {
      final day0 = buildItem(expiryDate: DateTime(2026, 5, 12));
      final day3 = buildItem(expiryDate: DateTime(2026, 5, 15));

      expect(day0.computeStatus(referenceDate: today), ExpiryStatus.expiringSoon);
      expect(day3.computeStatus(referenceDate: today), ExpiryStatus.expiringSoon);
    });

    test('trạng thái expired khi ngày hết hạn < hôm nay', () {
      final item = buildItem(expiryDate: DateTime(2026, 5, 11));
      expect(item.daysRemaining(today), -1);
      expect(item.computeStatus(referenceDate: today), ExpiryStatus.expired);
    });

    test('ưu tiên trạng thái consumed khi người dùng đã đánh dấu sử dụng xong', () {
      final item = buildItem(
        expiryDate: DateTime(2026, 5, 10),
        isConsumed: true,
      );
      expect(item.computeStatus(referenceDate: today), ExpiryStatus.consumed);
    });
  });
}
