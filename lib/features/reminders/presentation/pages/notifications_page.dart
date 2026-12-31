import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_tokens.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/widgets/state_view.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../inventory/domain/entities/food_item.dart';
import '../../domain/entities/reminder.dart';

/// Màn hình 06: Thông báo & Cài đặt nhắc nhở (`NotificationsPage`).
/// Cho phép cấu hình mốc nhắc trước hạn (1, 2, 3, 5 ngày),
/// hiển thị danh sách lịch nhắc và mở thẳng chi tiết món khi chạm.
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  static const List<int> _leadDayOptions = [1, 2, 3, 5];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daysBeforeAsync = ref.watch(reminderDaysBeforeProvider);
    final remindersAsync = ref.watch(remindersListProvider);
    final foodsAsync = ref.watch(activeFoodsStreamProvider);

    final activeDays = daysBeforeAsync.value ?? 2;
    final foodsById = <String, FoodItem>{
      for (final item in foodsAsync.value ?? const <FoodItem>[]) item.id: item,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nhắc nhở hạn sử dụng'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTokens.md),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: AppTokens.xs),
                        Expanded(
                          child: Text(
                            'Mốc nhắc trước hạn (08:00 sáng)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.xs),
                    Text(
                      'Tự động gửi thông báo cục bộ trước ngày hết hạn của thực phẩm còn hạn trong kho.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: AppTokens.sm),
                    Wrap(
                      spacing: AppTokens.xs,
                      runSpacing: AppTokens.xs,
                      children: _leadDayOptions.map((days) {
                        return ChoiceChip(
                          label: Text('Trước $days ngày'),
                          selected: activeDays == days,
                          onSelected: (_) async {
                            await ref
                                .read(reminderDaysBeforeProvider.notifier)
                                .updateDaysBefore(days);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Đã cập nhật nhắc trước $days ngày cho toàn bộ kho.',
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.md),
            child: Text(
              'Lịch nhắc đang hoạt động',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(height: AppTokens.xs),
          Expanded(
            child: remindersAsync.when(
              loading: () => const LoadingStateView(
                label: 'Đang tải danh sách nhắc nhở...',
              ),
              error: (_, _) => StateView(
                icon: Icons.error_outline_rounded,
                title: 'Không thể tải lịch nhắc',
                message: 'Đã xảy ra lỗi khi đọc danh sách nhắc nhở cục bộ.',
                isError: true,
                primaryActionLabel: 'Thử lại',
                onPrimaryAction: () => ref.invalidate(remindersListProvider),
              ),
              data: (reminders) {
                if (reminders.isEmpty) {
                  return StateView(
                    icon: Icons.notifications_off_outlined,
                    title: 'Chưa có lịch nhắc nào',
                    message:
                        'Khi bạn quét và lưu thực phẩm mới, ExpiryEye sẽ tự động tạo lịch nhắc trước hạn tại đây.',
                    primaryActionLabel: 'Quét thực phẩm mới',
                    onPrimaryAction: () =>
                        Navigator.pushNamed(context, AppRoutes.scan),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.md,
                    AppTokens.xs,
                    AppTokens.md,
                    AppTokens.lg,
                  ),
                  itemCount: reminders.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppTokens.xs),
                  itemBuilder: (context, index) {
                    final reminder = reminders[index];
                    final food = foodsById[reminder.foodItemId];
                    return _ReminderCard(
                      reminder: reminder,
                      food: food,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.detail,
                        arguments: reminder.foodItemId,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final FoodItem? food;
  final VoidCallback onTap;

  const _ReminderCard({
    required this.reminder,
    required this.food,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final notifyText =
        DateFormat('dd/MM/yyyy • HH:mm').format(reminder.notifyAt);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.sm),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: colorScheme.primaryContainer,
                foregroundColor: colorScheme.primary,
                child: const Icon(Icons.alarm_rounded),
              ),
              const SizedBox(width: AppTokens.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            food?.name ?? 'Thực phẩm đã lưu',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (food != null) ...[
                          const SizedBox(width: AppTokens.xs),
                          StatusBadge(status: food!.computeStatus()),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppTokens.xxs),
                    Text(
                      'Nhắc lúc: $notifyText',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.xs),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
