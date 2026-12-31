import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/inventory/data/repositories/local_food_repository.dart';
import '../../features/inventory/domain/entities/food_enums.dart';
import '../../features/inventory/domain/entities/food_item.dart';
import '../../features/inventory/domain/entities/inventory_summary.dart';
import '../../features/inventory/domain/repositories/i_food_repository.dart';
import '../../features/reminders/data/repositories/local_reminder_service.dart';
import '../../features/reminders/domain/entities/reminder.dart';
import '../../features/reminders/domain/repositories/i_reminder_service.dart';
import '../../features/scanner/domain/services/i_ocr_service.dart';
import '../database/app_database.dart';
import '../services/image_storage_service.dart';
import '../services/notification_service.dart';
import '../services/ocr_service.dart';

/// Khóa điều hướng toàn cục hỗ trợ deep-linking từ Notification (`third-party-integration.md`).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

// --- Infrastructure / Service Providers ---

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final imageStorageServiceProvider = Provider<ImageStorageService>((ref) {
  return const ImageStorageService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final foodRepositoryProvider = Provider<IFoodRepository>((ref) {
  final repo = LocalFoodRepository(
    appDatabase: ref.watch(appDatabaseProvider),
    imageStorage: ref.watch(imageStorageServiceProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

final ocrServiceProvider = Provider<IOcrService>((ref) {
  final service = MlKitOcrService();
  ref.onDispose(service.dispose);
  return service;
});

final reminderServiceProvider = Provider<IReminderService>((ref) {
  return LocalReminderService(
    appDatabase: ref.watch(appDatabaseProvider),
    notificationService: ref.watch(notificationServiceProvider),
  );
});

// --- Theme Mode State ---

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  void setMode(ThemeMode mode) {
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

// --- Inventory & Dashboard Providers ---

/// Stream danh sách toàn bộ thực phẩm đang hoạt động (chưa đánh dấu đã dùng).
final activeFoodsStreamProvider = StreamProvider<List<FoodItem>>((ref) {
  final repo = ref.watch(foodRepositoryProvider);
  return repo.watchFoods();
});

/// Bộ lọc tìm kiếm cho màn hình Kho thực phẩm (`InventoryPage`).
@immutable
class InventoryFilter {
  final ExpiryStatus? status;
  final String searchQuery;

  const InventoryFilter({
    this.status,
    this.searchQuery = '',
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InventoryFilter &&
        other.status == status &&
        other.searchQuery == searchQuery;
  }

  @override
  int get hashCode => Object.hash(status, searchQuery);
}

final filteredFoodsProvider =
    StreamProvider.family<List<FoodItem>, InventoryFilter>((ref, filter) {
  final repo = ref.watch(foodRepositoryProvider);
  return repo.watchFoods(
    filterStatus: filter.status,
    searchQuery: filter.searchQuery,
  );
});

/// Thống kê Dashboard tự động cập nhật mỗi khi danh sách kho thay đổi.
final inventorySummaryProvider = Provider<AsyncValue<InventorySummary>>((ref) {
  final activeFoodsAsync = ref.watch(activeFoodsStreamProvider);
  return activeFoodsAsync.whenData((items) {
    var fresh = 0;
    var expiringSoon = 0;
    var expired = 0;

    for (final item in items) {
      switch (item.computeStatus()) {
        case ExpiryStatus.fresh:
          fresh++;
        case ExpiryStatus.expiringSoon:
          expiringSoon++;
        case ExpiryStatus.expired:
          expired++;
        case ExpiryStatus.consumed:
          break;
      }
    }

    return InventorySummary(
      freshCount: fresh,
      expiringSoonCount: expiringSoon,
      expiredCount: expired,
    );
  });
});

/// Chi tiết một thực phẩm theo ID.
final foodDetailProvider =
    FutureProvider.family<FoodItem?, String>((ref, foodId) async {
  // Lắng nghe thay đổi kho để tự làm mới màn hình chi tiết
  ref.watch(activeFoodsStreamProvider);
  final repo = ref.watch(foodRepositoryProvider);
  return repo.getFoodById(foodId);
});

// --- Reminders Providers ---

final remindersListProvider = FutureProvider<List<Reminder>>((ref) async {
  ref.watch(activeFoodsStreamProvider);
  final service = ref.watch(reminderServiceProvider);
  return service.getAllReminders();
});

class ReminderDaysNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    final service = ref.watch(reminderServiceProvider);
    return service.getReminderDaysBefore();
  }

  Future<void> updateDaysBefore(int days) async {
    state = AsyncData(days);
    final service = ref.read(reminderServiceProvider);
    await service.setReminderDaysBefore(days);

    // Cập nhật lại lịch nhắc cho toàn bộ thực phẩm còn hạn trong kho
    final foods = ref.read(activeFoodsStreamProvider).value ?? const [];
    for (final item in foods) {
      if (!item.isConsumed && item.computeStatus() != ExpiryStatus.expired) {
        await service.scheduleReminder(item, daysBefore: days);
      }
    }
    ref.invalidate(remindersListProvider);
  }
}

final reminderDaysBeforeProvider =
    AsyncNotifierProvider<ReminderDaysNotifier, int>(ReminderDaysNotifier.new);

// --- Application Controller (Orchestrates Domain Events BR-02, BR-05) ---

class FoodActionsController {
  final Ref _ref;

  const FoodActionsController(this._ref);

  /// `FoodSavedEvent`: Lưu thực phẩm vào DB và lên lịch nhắc nhở nếu còn hạn.
  Future<void> saveFoodAndScheduleReminder(FoodItem item) async {
    final repo = _ref.read(foodRepositoryProvider);
    final reminderService = _ref.read(reminderServiceProvider);

    await repo.saveFood(item);

    if (!item.isConsumed && item.computeStatus() != ExpiryStatus.expired) {
      final daysBefore = await reminderService.getReminderDaysBefore();
      await reminderService.scheduleReminder(item, daysBefore: daysBefore);
    } else {
      await reminderService.cancelRemindersForFood(item.id);
    }
    _ref.invalidate(remindersListProvider);
  }

  /// `FoodConsumedEvent`: Đánh dấu đã dùng và hủy toàn bộ lịch nhắc của món.
  Future<void> markAsConsumed(String foodItemId) async {
    final repo = _ref.read(foodRepositoryProvider);
    final reminderService = _ref.read(reminderServiceProvider);

    await repo.markAsConsumed(foodItemId);
    await reminderService.cancelRemindersForFood(foodItemId);
    _ref.invalidate(remindersListProvider);
  }

  /// Xóa thực phẩm, dọn ảnh vật lý và hủy lịch nhắc.
  Future<void> deleteFood(String foodItemId) async {
    final repo = _ref.read(foodRepositoryProvider);
    final reminderService = _ref.read(reminderServiceProvider);

    await reminderService.cancelRemindersForFood(foodItemId);
    await repo.deleteFood(foodItemId);
    _ref.invalidate(remindersListProvider);
  }
}

final foodActionsControllerProvider = Provider<FoodActionsController>((ref) {
  return FoodActionsController(ref);
});
