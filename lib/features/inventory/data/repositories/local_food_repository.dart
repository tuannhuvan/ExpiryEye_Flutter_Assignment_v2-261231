import 'dart:async';

import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/image_storage_service.dart';
import '../../domain/entities/food_enums.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/entities/inventory_summary.dart';
import '../../domain/repositories/i_food_repository.dart';
import '../models/food_item_dto.dart';

/// Triển khai `IFoodRepository` cục bộ sử dụng SQLite + Reactive Broadcast Stream.
/// Đảm bảo Single Source of Truth (`be-rules.md`) và Sandbox Image Safety (`security-rbac.md`).
class LocalFoodRepository implements IFoodRepository {
  final AppDatabase _appDatabase;
  final ImageStorageService? _imageStorage;
  final StreamController<void> _changeController =
      StreamController<void>.broadcast();

  LocalFoodRepository({
    required this._appDatabase,
    this._imageStorage,
  });

  void _notifyChanged() {
    if (!_changeController.isClosed) {
      _changeController.add(null);
    }
  }

  Future<List<FoodItem>> _queryFoods({
    ExpiryStatus? filterStatus,
    String? searchQuery,
  }) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.tableFoodItems,
      orderBy: '${FoodItemDto.colExpiryDate} ASC, ${FoodItemDto.colCreatedAt} DESC',
    );

    final query = searchQuery?.trim().toLowerCase() ?? '';
    final allItems = rows.map(FoodItemDto.fromMap).toList();

    return allItems.where((item) {
      final status = item.computeStatus();

      // Nếu không lọc riêng `consumed`, ẩn các món đã dùng khỏi danh sách kho chính
      if (filterStatus == null) {
        if (item.isConsumed) return false;
      } else if (status != filterStatus) {
        return false;
      }

      if (query.isNotEmpty) {
        final nameMatches = item.name.toLowerCase().contains(query);
        final locationMatches =
            item.storageLocation.displayName.toLowerCase().contains(query);
        if (!nameMatches && !locationMatches) return false;
      }
      return true;
    }).toList();
  }

  @override
  Stream<List<FoodItem>> watchFoods({
    ExpiryStatus? filterStatus,
    String? searchQuery,
  }) async* {
    yield await _queryFoods(
      filterStatus: filterStatus,
      searchQuery: searchQuery,
    );
    await for (final _ in _changeController.stream) {
      yield await _queryFoods(
        filterStatus: filterStatus,
        searchQuery: searchQuery,
      );
    }
  }

  @override
  Future<FoodItem?> getFoodById(String id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.tableFoodItems,
      where: '${FoodItemDto.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return FoodItemDto.fromMap(rows.first);
  }

  @override
  Future<void> saveFood(FoodItem item) async {
    final persistedPhoto = _imageStorage != null
        ? await _imageStorage.persistImage(item.photoPath)
        : item.photoPath;

    final itemToSave = item.copyWith(
      photoPath: persistedPhoto,
      clearPhotoPath: persistedPhoto == null,
    );

    final db = await _appDatabase.database;
    await db.insert(
      AppDatabase.tableFoodItems,
      FoodItemDto.toMap(itemToSave),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _notifyChanged();
  }

  @override
  Future<void> markAsConsumed(String id) async {
    final db = await _appDatabase.database;
    await db.update(
      AppDatabase.tableFoodItems,
      {FoodItemDto.colStatus: FoodItemDto.statusConsumed},
      where: '${FoodItemDto.colId} = ?',
      whereArgs: [id],
    );
    _notifyChanged();
  }

  @override
  Future<void> deleteFood(String id) async {
    final existing = await getFoodById(id);
    final db = await _appDatabase.database;
    await db.delete(
      AppDatabase.tableFoodItems,
      where: '${FoodItemDto.colId} = ?',
      whereArgs: [id],
    );

    if (existing?.photoPath != null && _imageStorage != null) {
      await _imageStorage.deleteImageIfInSandbox(existing!.photoPath);
    }
    _notifyChanged();
  }

  @override
  Future<InventorySummary> getSummary() async {
    final db = await _appDatabase.database;
    final rows = await db.query(AppDatabase.tableFoodItems);
    final items = rows.map(FoodItemDto.fromMap);

    var fresh = 0;
    var expiringSoon = 0;
    var expired = 0;
    var consumed = 0;

    for (final item in items) {
      switch (item.computeStatus()) {
        case ExpiryStatus.fresh:
          fresh++;
        case ExpiryStatus.expiringSoon:
          expiringSoon++;
        case ExpiryStatus.expired:
          expired++;
        case ExpiryStatus.consumed:
          consumed++;
      }
    }

    return InventorySummary(
      freshCount: fresh,
      expiringSoonCount: expiringSoon,
      expiredCount: expired,
      consumedCount: consumed,
    );
  }

  /// Khởi tạo dữ liệu mẫu nhất quán khi mở app lần đầu (kho trống),
  /// sử dụng các thực phẩm được mô tả trực tiếp trong tài liệu dự án
  /// (`database-schema.md`, `feedback-loop.md`, `ExpiryEye_Flutter_Assignment_v2`).
  Future<List<FoodItem>> seedDemoDataIfEmpty() async {
    final db = await _appDatabase.database;
    final countResult = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM ${AppDatabase.tableFoodItems}'),
    );
    if ((countResult ?? 0) > 0) return const [];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final demoItems = <FoodItem>[
      FoodItem(
        id: 'demo-sua-tuoi',
        name: 'Sữa tươi thanh trùng',
        expiryDate: today.add(const Duration(days: 1)),
        quantity: 1,
        unit: 'hộp',
        storageLocation: StorageLocation.fridge,
        createdAt: now.subtract(const Duration(days: 2)),
        ocrConfidence: 0.90,
      ),
      FoodItem(
        id: 'demo-dau-tay',
        name: 'Dâu tây Đà Lạt',
        expiryDate: today.add(const Duration(days: 2)),
        quantity: 400,
        unit: 'g',
        storageLocation: StorageLocation.fridge,
        createdAt: now.subtract(const Duration(days: 1)),
        ocrConfidence: 0.90,
      ),
      FoodItem(
        id: 'demo-thit-ga',
        name: 'Ức gà đóng khay siêu thị',
        expiryDate: today.subtract(const Duration(days: 1)),
        quantity: 500,
        unit: 'g',
        storageLocation: StorageLocation.fridge,
        createdAt: now.subtract(const Duration(days: 4)),
        ocrConfidence: 0.72,
      ),
      FoodItem(
        id: 'demo-sua-chua',
        name: 'Sữa chua không đường',
        expiryDate: today.add(const Duration(days: 9)),
        quantity: 4,
        unit: 'hộp',
        storageLocation: StorageLocation.fridge,
        createdAt: now.subtract(const Duration(hours: 6)),
        ocrConfidence: 0.90,
      ),
      FoodItem(
        id: 'demo-do-hop',
        name: 'Cá ngừ ngâm dầu đóng hộp',
        expiryDate: today.add(const Duration(days: 45)),
        quantity: 2,
        unit: 'lon',
        storageLocation: StorageLocation.pantry,
        createdAt: now.subtract(const Duration(days: 5)),
        ocrConfidence: 0.90,
      ),
    ];

    await db.transaction((txn) async {
      for (final item in demoItems) {
        await txn.insert(
          AppDatabase.tableFoodItems,
          FoodItemDto.toMap(item),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });

    _notifyChanged();
    return demoItems;
  }

  Future<void> dispose() async {
    await _changeController.close();
  }
}
