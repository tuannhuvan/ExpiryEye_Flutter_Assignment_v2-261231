# Mô hình dữ liệu miền nghiệp vụ (Domain Models)

Các thực thể trong tầng `domain` được thiết kế bất biến (`immutable`) và độc lập hoàn toàn với framework UI.

## 1. Enum định nghĩa trạng thái & phân loại
```dart
/// Trạng thái hạn sử dụng được tính toán động dựa trên ngày hiện tại
enum ExpiryStatus {
  fresh,         // Còn dùng tốt (> ngưỡng cảnh báo, ví dụ > 3 ngày)
  expiringSoon,  // Sắp hết hạn (từ 0 đến ngưỡng cảnh báo)
  expired,       // Đã quá hạn sử dụng (< 0 ngày)
  consumed,      // Người dùng đã đánh dấu sử dụng xong
}

/// Vị trí lưu trữ trong nhà
enum StorageLocation {
  fridge,   // Ngăn mát tủ lạnh
  freezer,  // Ngăn đông
  pantry,   // Tủ khô / Nhiệt độ phòng
}

/// Loại mốc ngày đọc được từ nhãn bao bì
enum DateLabelType {
  exp,          // Hạn sử dụng (HSD, EXP, Use by)
  bestBefore,   // Sử dụng tốt nhất trước ngày (BB, Best before)
  mfg,          // Ngày sản xuất (NSX, MFG - cần loại trừ khi chọn HSD)
  unknown,      // Ngày đứng độc lập không kèm nhãn từ khóa
}
```

## 2. Thực thể `FoodItem`
```dart
class FoodItem {
  final String id;
  final String name;
  final String? photoPath;
  final DateTime expiryDate;
  final double quantity;
  final String unit;
  final StorageLocation storageLocation;
  final bool isConsumed;
  final DateTime createdAt;
  final double ocrConfidence;

  const FoodItem({
    required this.id,
    required this.name,
    this.photoPath,
    required this.expiryDate,
    this.quantity = 1.0,
    this.unit = 'món',
    this.storageLocation = StorageLocation.fridge,
    this.isConsumed = false,
    required this.createdAt,
    this.ocrConfidence = 1.0,
  });

  /// Tính số ngày còn lại so với thời điểm chuẩn (mặc định là hôm nay)
  int daysRemaining([DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return target.difference(today).inDays;
  }

  /// Xác định trạng thái màu sắc & phân loại nghiệp vụ
  ExpiryStatus computeStatus({int warningThresholdDays = 3, DateTime? referenceDate}) {
    if (isConsumed) return ExpiryStatus.consumed;
    final days = daysRemaining(referenceDate);
    if (days < 0) return ExpiryStatus.expired;
    if (days <= warningThresholdDays) return ExpiryStatus.expiringSoon;
    return ExpiryStatus.fresh;
  }
}
```

## 3. Thực thể `Reminder` & `OcrDraftResult`
```dart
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
}

class OcrDraftResult {
  final String photoPath;
  final String? detectedName;
  final DateTime? detectedExpiryDate;
  final double? detectedQuantity;
  final String? detectedUnit;
  final double confidence;
  final String rawText;

  const OcrDraftResult({
    required this.photoPath,
    this.detectedName,
    this.detectedExpiryDate,
    this.detectedQuantity,
    this.detectedUnit,
    required this.confidence,
    required this.rawText,
  });

  bool get needsManualDateEntry => detectedExpiryDate == null || confidence < 0.70;
}
```
