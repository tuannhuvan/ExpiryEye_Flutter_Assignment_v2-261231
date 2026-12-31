import 'package:expiry_eye/app.dart';
import 'package:expiry_eye/core/providers/app_providers.dart';
import 'package:expiry_eye/features/inventory/domain/entities/food_enums.dart';
import 'package:expiry_eye/features/inventory/domain/entities/food_item.dart';
import 'package:expiry_eye/features/inventory/domain/entities/inventory_summary.dart';
import 'package:expiry_eye/features/inventory/domain/repositories/i_food_repository.dart';
import 'package:expiry_eye/features/inventory/presentation/pages/inventory_page.dart';
import 'package:expiry_eye/features/reminders/domain/entities/reminder.dart';
import 'package:expiry_eye/features/reminders/domain/repositories/i_reminder_service.dart';
import 'package:expiry_eye/features/scanner/domain/entities/ocr_draft_result.dart';
import 'package:expiry_eye/features/scanner/presentation/pages/ocr_confirm_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFoodRepository implements IFoodRepository {
  final List<FoodItem> items;

  _FakeFoodRepository(this.items);

  @override
  Future<void> deleteFood(String id) async {
    items.removeWhere((e) => e.id == id);
  }

  @override
  Future<FoodItem?> getFoodById(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<InventorySummary> getSummary() async {
    return InventorySummary(
      freshCount: items.where((e) => e.computeStatus() == ExpiryStatus.fresh).length,
      expiringSoonCount:
          items.where((e) => e.computeStatus() == ExpiryStatus.expiringSoon).length,
      expiredCount:
          items.where((e) => e.computeStatus() == ExpiryStatus.expired).length,
    );
  }

  @override
  Future<void> markAsConsumed(String id) async {
    final idx = items.indexWhere((e) => e.id == id);
    if (idx != -1) {
      items[idx] = items[idx].copyWith(isConsumed: true);
    }
  }

  @override
  Future<void> saveFood(FoodItem item) async {
    items.add(item);
  }

  @override
  Stream<List<FoodItem>> watchFoods({
    ExpiryStatus? filterStatus,
    String? searchQuery,
  }) {
    final query = searchQuery?.trim().toLowerCase() ?? '';
    final filtered = items.where((item) {
      if (filterStatus == null && item.isConsumed) return false;
      if (filterStatus != null && item.computeStatus() != filterStatus) {
        return false;
      }
      if (query.isNotEmpty && !item.name.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();
    return Stream.value(filtered);
  }
}

class _FakeReminderService implements IReminderService {
  int _daysBefore = 2;

  @override
  Future<void> cancelRemindersForFood(String foodItemId) async {}

  @override
  Future<List<Reminder>> getAllReminders() async => const [];

  @override
  Future<int> getReminderDaysBefore() async => _daysBefore;

  @override
  Future<Reminder> scheduleReminder(FoodItem item, {int daysBefore = 2}) async {
    return Reminder(
      id: 'rem-1',
      foodItemId: item.id,
      notifyAt: item.expiryDate.subtract(Duration(days: daysBefore)),
    );
  }

  @override
  Future<void> setReminderDaysBefore(int daysBefore) async {
    _daysBefore = daysBefore;
  }
}

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  List<FoodItem> sampleFoods() => [
        FoodItem(
          id: '1',
          name: 'Sữa tươi thanh trùng',
          expiryDate: today.add(const Duration(days: 1)),
          quantity: 1,
          unit: 'hộp',
          storageLocation: StorageLocation.fridge,
          createdAt: now,
        ),
        FoodItem(
          id: '2',
          name: 'Sữa chua không đường',
          expiryDate: today.add(const Duration(days: 10)),
          quantity: 4,
          unit: 'hộp',
          storageLocation: StorageLocation.fridge,
          createdAt: now,
        ),
      ];

  testWidgets('HomePage hiển thị thống kê, danh sách ưu tiên và nút Quét nhãn',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          foodRepositoryProvider.overrideWithValue(
            _FakeFoodRepository(sampleFoods()),
          ),
          reminderServiceProvider.overrideWithValue(_FakeReminderService()),
        ],
        child: const ExpiryEyeApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ExpiryEye'), findsOneWidget);
    expect(find.text('Quét nhãn'), findsOneWidget);
    expect(find.text('Sữa tươi thanh trùng'), findsOneWidget);
    expect(find.text('Sữa chua không đường'), findsOneWidget);
  });

  testWidgets(
      'OcrConfirmPage tuân thủ BR-03: khóa nút Lưu khi thiếu ngày HSD và mở lại khi chọn nhanh +7 ngày',
      (tester) async {
    const blurryDraft = OcrDraftResult(
      photoPath: '',
      detectedName: 'Dâu tây',
      detectedExpiryDate: null,
      confidence: 0.0,
      rawText: 'DÂU TÂY',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          foodRepositoryProvider.overrideWithValue(_FakeFoodRepository([])),
          reminderServiceProvider.overrideWithValue(_FakeReminderService()),
        ],
        child: const MaterialApp(
          home: OcrConfirmPage(draft: blurryDraft),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cần chọn ngày HSD thủ công'), findsOneWidget);
    expect(find.text('Chọn ngày HSD để lưu'), findsOneWidget);

    // Chạm nút 1 chạm "+7 ngày"
    await tester.tap(find.text('+7 ngày'));
    await tester.pumpAndSettle();

    expect(find.text('Lưu vào kho thực phẩm'), findsOneWidget);
  });

  testWidgets('InventoryPage chuyển đổi ListView (<600dp) và GridView (>=600dp)',
      (tester) async {
    final repo = _FakeFoodRepository(sampleFoods());

    // Mobile portrait: 400x800 -> ListView
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          foodRepositoryProvider.overrideWithValue(repo),
          reminderServiceProvider.overrideWithValue(_FakeReminderService()),
        ],
        child: const MaterialApp(home: InventoryPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsNothing);

    // Tablet width: 800x900 -> GridView
    tester.view.physicalSize = const Size(800, 900);
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
  });
}
