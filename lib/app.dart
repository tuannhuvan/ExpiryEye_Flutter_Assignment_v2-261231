import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_routes.dart';
import 'core/providers/app_providers.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/state_view.dart';
import 'features/dashboard/presentation/pages/home_page.dart';
import 'features/inventory/domain/entities/food_enums.dart';
import 'features/inventory/presentation/pages/food_detail_page.dart';
import 'features/inventory/presentation/pages/inventory_page.dart';
import 'features/reminders/presentation/pages/notifications_page.dart';
import 'features/scanner/domain/entities/ocr_draft_result.dart';
import 'features/scanner/presentation/pages/ocr_confirm_page.dart';
import 'features/scanner/presentation/pages/scanner_page.dart';

/// Root MaterialApp cấu hình Light/Dark Material 3 Theme và Named Routes an toàn.
/// Tuân thủ `docs/contracts/event-contract.md` và `docs/core-rules/security-rbac.md`
/// (kiểm tra kiểu `arguments` an toàn, không dùng ép kiểu `as`).
class ExpiryEyeApp extends ConsumerWidget {
  const ExpiryEyeApp({super.key});

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HomePage(),
        );
      case AppRoutes.scan:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ScannerPage(),
        );
      case AppRoutes.confirm:
        if (args is OcrDraftResult) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => OcrConfirmPage(draft: args),
          );
        }
        return _invalidArgsRoute(
          settings,
          'Thiếu dữ liệu bản nháp OCR để xác nhận.',
        );
      case AppRoutes.inventory:
        final filter = args is ExpiryStatus ? args : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => InventoryPage(initialFilter: filter),
        );
      case AppRoutes.detail:
        if (args is String && args.isNotEmpty) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => FoodDetailPage(foodItemId: args),
          );
        }
        return _invalidArgsRoute(
          settings,
          'Thiếu mã định danh thực phẩm để xem chi tiết.',
        );
      case AppRoutes.notifications:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const NotificationsPage(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HomePage(),
        );
    }
  }

  MaterialPageRoute<void> _invalidArgsRoute(
    RouteSettings settings,
    String message,
  ) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Điều hướng không hợp lệ')),
        body: StateView(
          icon: Icons.warning_amber_rounded,
          title: 'Không thể mở màn hình',
          message: message,
          isError: true,
          primaryActionLabel: 'Về Trang chủ',
          onPrimaryAction: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'ExpiryEye',
      debugShowCheckedModeBanner: false,
      navigatorKey: rootNavigatorKey,
      themeMode: themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      initialRoute: AppRoutes.home,
      onGenerateRoute: _onGenerateRoute,
    );
  }
}
