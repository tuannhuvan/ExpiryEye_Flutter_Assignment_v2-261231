import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_tokens.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/food_item_card.dart';
import '../../../../core/widgets/state_view.dart';
import '../../../inventory/domain/entities/food_enums.dart';
import '../../../inventory/domain/entities/food_item.dart';
import '../../../inventory/domain/entities/inventory_summary.dart';

/// Màn hình 01: Trang chủ (`HomePage`).
/// Hiển thị thống kê nhanh (Sắp hết hạn, Còn dùng tốt, Hết hạn),
/// danh sách ưu tiên theo ngày gần nhất và thanh điều hướng có nút Quét nổi bật ở trung tâm.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Future<void> _handleMarkConsumed(
    BuildContext context,
    WidgetRef ref,
    FoodItem item,
  ) async {
    await ref.read(foodActionsControllerProvider).markAsConsumed(item.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã đánh dấu "${item.name}" là đã dùng và hủy nhắc nhở.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foodsAsync = ref.watch(activeFoodsStreamProvider);
    final summaryAsync = ref.watch(inventorySummaryProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const _BrandTitle(),
        actions: [
          IconButton(
            tooltip: themeMode == ThemeMode.dark
                ? 'Chuyển sang giao diện sáng'
                : 'Chuyển sang giao diện tối',
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Nhắc nhở hạn sử dụng',
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.notifications),
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: foodsAsync.when(
        loading: () => const LoadingStateView(
          label: 'Đang tải danh sách tủ lạnh...',
        ),
        error: (error, _) => StateView(
          icon: Icons.error_outline_rounded,
          title: 'Không thể đọc dữ liệu kho',
          message: 'Đã xảy ra lỗi khi tải danh sách thực phẩm cục bộ.',
          isError: true,
          primaryActionLabel: 'Thử lại',
          onPrimaryAction: () => ref.invalidate(activeFoodsStreamProvider),
        ),
        data: (foods) {
          final summary = summaryAsync.value ?? InventorySummary.empty;
          return _HomeBody(
            summary: summary,
            foods: foods,
            onTapStat: (status) => Navigator.pushNamed(
              context,
              AppRoutes.inventory,
              arguments: status,
            ),
            onOpenScan: () => Navigator.pushNamed(context, AppRoutes.scan),
            onOpenInventory: () =>
                Navigator.pushNamed(context, AppRoutes.inventory),
            onOpenDetail: (id) => Navigator.pushNamed(
              context,
              AppRoutes.detail,
              arguments: id,
            ),
            onMarkConsumed: (item) => _handleMarkConsumed(context, ref, item),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.scan),
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: const Text('Quét nhãn'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _HomeBottomBar(
        onOpenInventory: () =>
            Navigator.pushNamed(context, AppRoutes.inventory),
        onOpenNotifications: () =>
            Navigator.pushNamed(context, AppRoutes.notifications),
      ),
    );
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.eco_rounded, color: colorScheme.primary),
        const SizedBox(width: AppTokens.xs),
        Flexible(
          child: Text(
            'ExpiryEye',
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _HomeBody extends StatelessWidget {
  final InventorySummary summary;
  final List<FoodItem> foods;
  final ValueChanged<ExpiryStatus> onTapStat;
  final VoidCallback onOpenScan;
  final VoidCallback onOpenInventory;
  final ValueChanged<String> onOpenDetail;
  final ValueChanged<FoodItem> onMarkConsumed;

  const _HomeBody({
    required this.summary,
    required this.foods,
    required this.onTapStat,
    required this.onOpenScan,
    required this.onOpenInventory,
    required this.onOpenDetail,
    required this.onMarkConsumed,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    if (foods.isEmpty) {
      return StateView(
        icon: Icons.kitchen_outlined,
        title: 'Tủ lạnh của bạn đang trống',
        message:
            'Hướng camera vào nhãn bao bì để ExpiryEye tự động đọc tên và hạn sử dụng trong vài giây.',
        primaryActionLabel: 'Quét nhãn đầu tiên',
        onPrimaryAction: onOpenScan,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = AppTokens.gridColumnCountForWidth(constraints.maxWidth);
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.md,
                AppTokens.md,
                AppTokens.md,
                AppTokens.sm,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tổng quan tủ lạnh',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppTokens.sm),
                    _SummaryRow(summary: summary, onTapStat: onTapStat),
                    const SizedBox(height: AppTokens.lg),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Ưu tiên dùng sớm',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onOpenInventory,
                          child: Text(
                            'Xem tất cả (${foods.length})',
                            style: textTheme.labelLarge?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (columns == 1)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.md,
                  0,
                  AppTokens.md,
                  96,
                ),
                sliver: SliverList.separated(
                  itemCount: foods.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppTokens.xs),
                  itemBuilder: (context, index) {
                    final item = foods[index];
                    return FoodItemCard(
                      item: item,
                      onTap: () => onOpenDetail(item.id),
                      onMarkConsumed: () => onMarkConsumed(item),
                    );
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.md,
                  0,
                  AppTokens.md,
                  96,
                ),
                sliver: SliverGrid.builder(
                  itemCount: foods.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: AppTokens.sm,
                    mainAxisSpacing: AppTokens.sm,
                    mainAxisExtent: 92,
                  ),
                  itemBuilder: (context, index) {
                    final item = foods[index];
                    return FoodItemCard(
                      item: item,
                      onTap: () => onOpenDetail(item.id),
                      onMarkConsumed: () => onMarkConsumed(item),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final InventorySummary summary;
  final ValueChanged<ExpiryStatus> onTapStat;

  const _SummaryRow({
    required this.summary,
    required this.onTapStat,
  });

  @override
  Widget build(BuildContext context) {
    final statusColors = context.statusColors;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Sắp hết hạn',
            count: summary.expiringSoonCount,
            foreground: statusColors.expiringSoon,
            background: statusColors.expiringSoonContainer,
            icon: Icons.schedule_rounded,
            onTap: () => onTapStat(ExpiryStatus.expiringSoon),
          ),
        ),
        const SizedBox(width: AppTokens.xs),
        Expanded(
          child: _StatCard(
            label: 'Còn dùng tốt',
            count: summary.freshCount,
            foreground: statusColors.fresh,
            background: statusColors.freshContainer,
            icon: Icons.check_circle_outline_rounded,
            onTap: () => onTapStat(ExpiryStatus.fresh),
          ),
        ),
        const SizedBox(width: AppTokens.xs),
        Expanded(
          child: _StatCard(
            label: 'Hết hạn',
            count: summary.expiredCount,
            foreground: statusColors.expired,
            background: statusColors.expiredContainer,
            icon: Icons.error_outline_rounded,
            onTap: () => onTapStat(ExpiryStatus.expired),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color foreground;
  final Color background;
  final IconData icon;
  final VoidCallback onTap;

  const _StatCard({
    required this.label,
    required this.count,
    required this.foreground,
    required this.background,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: foreground, size: 20),
              const SizedBox(height: AppTokens.xs),
              Text(
                '$count',
                style: textTheme.headlineSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppTokens.xxs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeBottomBar extends StatelessWidget {
  final VoidCallback onOpenInventory;
  final VoidCallback onOpenNotifications;

  const _HomeBottomBar({
    required this.onOpenInventory,
    required this.onOpenNotifications,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: AppTokens.xs,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BottomNavAction(
            icon: Icons.inventory_2_outlined,
            label: 'Kho thực phẩm',
            color: colorScheme.onSurface,
            onTap: onOpenInventory,
          ),
          const SizedBox(width: 112),
          _BottomNavAction(
            icon: Icons.notifications_active_outlined,
            label: 'Thông báo',
            color: colorScheme.onSurface,
            onTap: onOpenNotifications,
          ),
        ],
      ),
    );
  }
}

class _BottomNavAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BottomNavAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppTokens.minTouchTarget,
          minHeight: AppTokens.minTouchTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.sm,
            vertical: AppTokens.xxs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
