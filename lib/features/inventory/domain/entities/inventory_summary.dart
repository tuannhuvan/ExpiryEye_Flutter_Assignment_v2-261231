/// Dữ liệu thống kê tổng quan cho màn hình Dashboard.
class InventorySummary {
  final int freshCount;
  final int expiringSoonCount;
  final int expiredCount;
  final int consumedCount;

  const InventorySummary({
    required this.freshCount,
    required this.expiringSoonCount,
    required this.expiredCount,
    this.consumedCount = 0,
  });

  static const InventorySummary empty = InventorySummary(
    freshCount: 0,
    expiringSoonCount: 0,
    expiredCount: 0,
    consumedCount: 0,
  );

  int get totalActiveCount => freshCount + expiringSoonCount + expiredCount;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InventorySummary &&
        other.freshCount == freshCount &&
        other.expiringSoonCount == expiringSoonCount &&
        other.expiredCount == expiredCount &&
        other.consumedCount == consumedCount;
  }

  @override
  int get hashCode => Object.hash(
        freshCount,
        expiringSoonCount,
        expiredCount,
        consumedCount,
      );
}
