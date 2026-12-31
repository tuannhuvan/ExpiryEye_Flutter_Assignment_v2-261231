import 'food_enums.dart';

/// Thực thể nghiệp vụ bất biến đại diện cho một món thực phẩm trong kho.
/// Thuần Dart — không phụ thuộc Flutter UI hay thư viện DB.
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

  /// Tính số ngày còn lại so với thời điểm chuẩn (mặc định là hôm nay).
  int daysRemaining([DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return target.difference(today).inDays;
  }

  /// Xác định trạng thái màu sắc & phân loại nghiệp vụ.
  ExpiryStatus computeStatus({
    int warningThresholdDays = 3,
    DateTime? referenceDate,
  }) {
    if (isConsumed) return ExpiryStatus.consumed;
    final days = daysRemaining(referenceDate);
    if (days < 0) return ExpiryStatus.expired;
    if (days <= warningThresholdDays) return ExpiryStatus.expiringSoon;
    return ExpiryStatus.fresh;
  }

  FoodItem copyWith({
    String? id,
    String? name,
    String? photoPath,
    bool clearPhotoPath = false,
    DateTime? expiryDate,
    double? quantity,
    String? unit,
    StorageLocation? storageLocation,
    bool? isConsumed,
    DateTime? createdAt,
    double? ocrConfidence,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
      expiryDate: expiryDate ?? this.expiryDate,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      storageLocation: storageLocation ?? this.storageLocation,
      isConsumed: isConsumed ?? this.isConsumed,
      createdAt: createdAt ?? this.createdAt,
      ocrConfidence: ocrConfidence ?? this.ocrConfidence,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FoodItem &&
        other.id == id &&
        other.name == name &&
        other.photoPath == photoPath &&
        other.expiryDate == expiryDate &&
        other.quantity == quantity &&
        other.unit == unit &&
        other.storageLocation == storageLocation &&
        other.isConsumed == isConsumed &&
        other.createdAt == createdAt &&
        other.ocrConfidence == ocrConfidence;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        photoPath,
        expiryDate,
        quantity,
        unit,
        storageLocation,
        isConsumed,
        createdAt,
        ocrConfidence,
      );
}
