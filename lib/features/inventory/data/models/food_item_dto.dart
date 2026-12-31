import '../../domain/entities/food_enums.dart';
import '../../domain/entities/food_item.dart';

/// DTO ánh xạ giữa bảng SQLite `food_items` và thực thể `FoodItem`.
/// Tuân thủ đúng tên cột tại `docs/contracts/database-schema.md`.
abstract final class FoodItemDto {
  static const String colId = 'id';
  static const String colName = 'name';
  static const String colPhotoPath = 'photo_path';
  static const String colExpiryDate = 'expiry_date';
  static const String colQuantity = 'quantity';
  static const String colUnit = 'unit';
  static const String colStorageLocation = 'storage_location';
  static const String colStatus = 'status';
  static const String colCreatedAt = 'created_at';
  static const String colOcrConfidence = 'ocr_confidence';

  static const String statusActive = 'active';
  static const String statusConsumed = 'consumed';

  static Map<String, Object?> toMap(FoodItem item) {
    final normalizedExpiry = DateTime(
      item.expiryDate.year,
      item.expiryDate.month,
      item.expiryDate.day,
    );

    return {
      colId: item.id,
      colName: item.name.trim(),
      colPhotoPath: item.photoPath,
      colExpiryDate: normalizedExpiry.millisecondsSinceEpoch,
      colQuantity: item.quantity,
      colUnit: item.unit.trim().isEmpty ? 'món' : item.unit.trim(),
      colStorageLocation: item.storageLocation.dbValue,
      colStatus: item.isConsumed ? statusConsumed : statusActive,
      colCreatedAt: item.createdAt.millisecondsSinceEpoch,
      colOcrConfidence: item.ocrConfidence,
    };
  }

  static FoodItem fromMap(Map<String, Object?> map) {
    final expiryMillis = (map[colExpiryDate] as num).toInt();
    final createdMillis = (map[colCreatedAt] as num).toInt();
    final rawExpiry = DateTime.fromMillisecondsSinceEpoch(expiryMillis);

    return FoodItem(
      id: map[colId] as String,
      name: map[colName] as String,
      photoPath: map[colPhotoPath] as String?,
      expiryDate: DateTime(rawExpiry.year, rawExpiry.month, rawExpiry.day),
      quantity: (map[colQuantity] as num).toDouble(),
      unit: map[colUnit] as String,
      storageLocation: StorageLocationLabelX.fromDbValue(
        map[colStorageLocation] as String,
      ),
      isConsumed: (map[colStatus] as String) == statusConsumed,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdMillis),
      ocrConfidence: (map[colOcrConfidence] as num).toDouble(),
    );
  }
}
