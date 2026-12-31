import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/constants/app_routes.dart';
import 'core/database/app_database.dart';
import 'core/providers/app_providers.dart';
import 'core/services/image_storage_service.dart';
import 'core/services/notification_service.dart';
import 'features/inventory/data/repositories/local_food_repository.dart';
import 'features/inventory/domain/entities/food_enums.dart';
import 'features/reminders/data/repositories/local_reminder_service.dart';

/// Điểm khởi chạy ứng dụng ExpiryEye.
/// Khởi tạo DB cục bộ, NotificationService (kèm deep-link handler),
/// seed dữ liệu mẫu nhất quán cho lần mở đầu tiên và thiết lập ProviderScope.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appDatabase = AppDatabase();
  const imageStorage = ImageStorageService();
  final notificationService = NotificationService();

  await notificationService.initialize(
    onNotificationTap: (foodItemId) {
      rootNavigatorKey.currentState?.pushNamed(
        AppRoutes.detail,
        arguments: foodItemId,
      );
    },
  );

  final foodRepository = LocalFoodRepository(
    appDatabase: appDatabase,
    imageStorage: imageStorage,
  );
  final reminderService = LocalReminderService(
    appDatabase: appDatabase,
    notificationService: notificationService,
  );

  // Seed dữ liệu demo nhất quán khi mở app lần đầu (Local-First, không cần đăng nhập)
  final seededItems = await foodRepository.seedDemoDataIfEmpty();
  if (seededItems.isNotEmpty) {
    final daysBefore = await reminderService.getReminderDaysBefore();
    for (final item in seededItems) {
      if (!item.isConsumed && item.computeStatus() != ExpiryStatus.expired) {
        await reminderService.scheduleReminder(item, daysBefore: daysBefore);
      }
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(appDatabase),
        imageStorageServiceProvider.overrideWithValue(imageStorage),
        notificationServiceProvider.overrideWithValue(notificationService),
        foodRepositoryProvider.overrideWithValue(foodRepository),
        reminderServiceProvider.overrideWithValue(reminderService),
      ],
      child: const ExpiryEyeApp(),
    ),
  );
}
