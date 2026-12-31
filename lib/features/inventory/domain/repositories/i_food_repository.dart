import '../entities/food_enums.dart';
import '../entities/food_item.dart';
import '../entities/inventory_summary.dart';

/// Hợp đồng Kho thực phẩm tại tầng Domain (`docs/contracts/api-contract.md`).
abstract interface class IFoodRepository {
  /// Lắng nghe danh sách thực phẩm theo thời gian thực (sắp xếp theo HSD tăng dần).
  Stream<List<FoodItem>> watchFoods({
    ExpiryStatus? filterStatus,
    String? searchQuery,
  });

  /// Lấy chi tiết một thực phẩm theo ID.
  Future<FoodItem?> getFoodById(String id);

  /// Thêm mới hoặc cập nhật thông tin thực phẩm.
  Future<void> saveFood(FoodItem item);

  /// Đánh dấu thực phẩm đã sử dụng xong.
  Future<void> markAsConsumed(String id);

  /// Xóa thực phẩm khỏi kho (bao gồm dọn dẹp ảnh cục bộ).
  Future<void> deleteFood(String id);

  /// Lấy số lượng thống kê cho Dashboard (Còn hạn, Sắp hết hạn, Hết hạn).
  Future<InventorySummary> getSummary();
}
