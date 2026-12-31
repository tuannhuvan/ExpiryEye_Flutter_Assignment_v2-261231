import 'package:expiry_eye/core/database/app_database.dart';
import 'package:expiry_eye/core/services/notification_service.dart';
import 'package:expiry_eye/features/inventory/data/repositories/local_food_repository.dart';
import 'package:expiry_eye/features/inventory/domain/entities/food_enums.dart';
import 'package:expiry_eye/features/inventory/domain/entities/food_item.dart';
import 'package:expiry_eye/features/reminders/data/repositories/local_reminder_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase appDatabase;
  late LocalFoodRepository foodRepository;
  late LocalReminderService reminderService;

  setUp(() {
    appDatabase = AppDatabase(
      customPath: inMemoryDatabasePath,
      databaseFactory: databaseFactoryFfi,
    );
    foodRepository = LocalFoodRepository(appDatabase: appDatabase);
    reminderService = LocalReminderService(
      appDatabase: appDatabase,
      notificationService: NotificationService(),
    );
  });

  tearDown(() async {
    await foodRepository.dispose();
    await appDatabase.close();
  });

  group('LocalFoodRepository & LocalReminderService (SQLite)', () {
    test('CRUD thực phẩm, lọc trạng thái, tìm kiếm và tính InventorySummary', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final freshItem = FoodItem(
        id: 'f-1',
        name: 'Sữa chua',
        expiryDate: today.add(const Duration(days: 10)),
        quantity: 4,
        unit: 'hộp',
        storageLocation: StorageLocation.fridge,
        createdAt: now,
      );
      final soonItem = FoodItem(
        id: 'f-2',
        name: 'Dâu tây',
        expiryDate: today.add(const Duration(days: 1)),
        quantity: 400,
        unit: 'g',
        storageLocation: StorageLocation.fridge,
        createdAt: now,
      );
      final expiredItem = FoodItem(
        id: 'f-3',
        name: 'Thịt gà',
        expiryDate: today.subtract(const Duration(days: 2)),
        quantity: 500,
        unit: 'g',
        storageLocation: StorageLocation.freezer,
        createdAt: now,
      );

      await foodRepository.saveFood(freshItem);
      await foodRepository.saveFood(soonItem);
      await foodRepository.saveFood(expiredItem);

      final summary = await foodRepository.getSummary();
      expect(summary.freshCount, 1);
      expect(summary.expiringSoonCount, 1);
      expect(summary.expiredCount, 1);
      expect(summary.totalActiveCount, 3);

      // Kiểm tra sắp xếp HSD tăng dần
      final allActive = await foodRepository.watchFoods().first;
      expect(allActive.map((e) => e.id).toList(), ['f-3', 'f-2', 'f-1']);

      // Kiểm tra tìm kiếm theo tên
      final searchResult =
          await foodRepository.watchFoods(searchQuery: 'dâu').first;
      expect(searchResult.length, 1);
      expect(searchResult.first.id, 'f-2');

      // Kiểm tra lọc theo trạng thái
      final expiringSoonList = await foodRepository
          .watchFoods(filterStatus: ExpiryStatus.expiringSoon)
          .first;
      expect(expiringSoonList.length, 1);
      expect(expiringSoonList.first.id, 'f-2');

      // Đánh dấu đã dùng
      await foodRepository.markAsConsumed('f-2');
      final consumedItem = await foodRepository.getFoodById('f-2');
      expect(consumedItem?.isConsumed, isTrue);

      final updatedSummary = await foodRepository.getSummary();
      expect(updatedSummary.expiringSoonCount, 0);
      expect(updatedSummary.consumedCount, 1);
    });

    test('ON DELETE CASCADE tự động xóa Reminder khi xóa FoodItem', () async {
      final now = DateTime.now();
      final item = FoodItem(
        id: 'f-cascade',
        name: 'Sữa tươi',
        expiryDate: DateTime(now.year, now.month, now.day + 5),
        createdAt: now,
      );

      await foodRepository.saveFood(item);
      await reminderService.scheduleReminder(item, daysBefore: 2);

      final remindersBefore = await reminderService.getAllReminders();
      expect(remindersBefore.length, 1);
      expect(remindersBefore.first.foodItemId, 'f-cascade');

      await foodRepository.deleteFood('f-cascade');

      final remindersAfter = await reminderService.getAllReminders();
      expect(remindersAfter, isEmpty);
    });
  });
}
