/// Trạng thái hạn sử dụng được tính toán động dựa trên ngày hiện tại.
enum ExpiryStatus {
  fresh,
  expiringSoon,
  expired,
  consumed,
}

/// Vị trí lưu trữ thực phẩm trong nhà.
enum StorageLocation {
  fridge,
  freezer,
  pantry,
}

/// Loại mốc ngày đọc được từ nhãn bao bì.
enum DateLabelType {
  exp,
  bestBefore,
  mfg,
  unknown,
}

extension ExpiryStatusLabelX on ExpiryStatus {
  String get displayName {
    switch (this) {
      case ExpiryStatus.fresh:
        return 'Còn dùng tốt';
      case ExpiryStatus.expiringSoon:
        return 'Sắp hết hạn';
      case ExpiryStatus.expired:
        return 'Hết hạn';
      case ExpiryStatus.consumed:
        return 'Đã dùng';
    }
  }
}

extension StorageLocationLabelX on StorageLocation {
  String get displayName {
    switch (this) {
      case StorageLocation.fridge:
        return 'Ngăn mát';
      case StorageLocation.freezer:
        return 'Ngăn đông';
      case StorageLocation.pantry:
        return 'Tủ khô';
    }
  }

  String get dbValue => name;

  static StorageLocation fromDbValue(String value) {
    return StorageLocation.values.firstWhere(
      (loc) => loc.name == value,
      orElse: () => StorageLocation.fridge,
    );
  }
}
