import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_tokens.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/state_view.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/food_enums.dart';
import '../../domain/entities/food_item.dart';

/// Màn hình 05: Chi tiết thực phẩm (`FoodDetailPage`).
/// Hiển thị ảnh chụp nhãn, đếm ngược ngày hết hạn, trạng thái màu,
/// thao tác Đánh dấu đã dùng hoặc Xóa (hủy nhắc nhở và dọn ảnh cục bộ).
class FoodDetailPage extends ConsumerWidget {
  final String foodItemId;

  const FoodDetailPage({
    super.key,
    required this.foodItemId,
  });

  Future<void> _handleMarkConsumed(
    BuildContext context,
    WidgetRef ref,
    FoodItem item,
  ) async {
    await ref.read(foodActionsControllerProvider).markAsConsumed(item.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã đánh dấu "${item.name}" là đã dùng và hủy lịch nhắc.'),
      ),
    );
    Navigator.pop(context);
  }

  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    FoodItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xóa thực phẩm?'),
          content: Text(
            'Bạn có chắc muốn xóa "${item.name}" khỏi kho? Lịch nhắc và ảnh nhãn liên quan cũng sẽ bị xóa.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    await ref.read(foodActionsControllerProvider).deleteFood(item.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã xóa "${item.name}" khỏi kho.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(foodDetailProvider(foodItemId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết thực phẩm'),
      ),
      body: detailAsync.when(
        loading: () => const LoadingStateView(
          label: 'Đang tải chi tiết thực phẩm...',
        ),
        error: (_, _) => StateView(
          icon: Icons.error_outline_rounded,
          title: 'Không thể tải chi tiết',
          message: 'Đã xảy ra lỗi khi đọc thông tin thực phẩm.',
          isError: true,
          primaryActionLabel: 'Quay lại',
          onPrimaryAction: () => Navigator.pop(context),
        ),
        data: (item) {
          if (item == null) {
            return StateView(
              icon: Icons.search_off_rounded,
              title: 'Không tìm thấy thực phẩm',
              message: 'Món thực phẩm này có thể đã bị xóa khỏi kho.',
              primaryActionLabel: 'Quay lại',
              onPrimaryAction: () => Navigator.pop(context),
            );
          }

          return _DetailBody(
            item: item,
            onMarkConsumed: () => _handleMarkConsumed(context, ref, item),
            onDelete: () => _handleDelete(context, ref, item),
          );
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onMarkConsumed;
  final VoidCallback onDelete;

  const _DetailBody({
    required this.item,
    required this.onMarkConsumed,
    required this.onDelete,
  });

  String _countdownHeadline(int days, ExpiryStatus status) {
    if (status == ExpiryStatus.consumed) return 'Đã sử dụng xong';
    if (days < 0) return 'Đã quá hạn ${days.abs()} ngày';
    if (days == 0) return 'Hết hạn trong hôm nay';
    if (days == 1) return 'Còn lại 1 ngày';
    return 'Còn lại $days ngày';
  }

  @override
  Widget build(BuildContext context) {
    final status = item.computeStatus();
    final days = item.daysRemaining();
    final statusColors = context.statusColors;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final (Color foreground, Color background) = switch (status) {
      ExpiryStatus.fresh => (statusColors.fresh, statusColors.freshContainer),
      ExpiryStatus.expiringSoon => (
          statusColors.expiringSoon,
          statusColors.expiringSoonContainer,
        ),
      ExpiryStatus.expired => (
          statusColors.expired,
          statusColors.expiredContainer,
        ),
      ExpiryStatus.consumed => (
          statusColors.consumed,
          statusColors.consumedContainer,
        ),
    };

    final formattedExpiry = DateFormat('dd/MM/yyyy').format(item.expiryDate);
    final formattedCreated =
        DateFormat('dd/MM/yyyy HH:mm').format(item.createdAt);
    final qtyText = item.quantity == item.quantity.roundToDouble()
        ? '${item.quantity.toInt()} ${item.unit}'
        : '${item.quantity.toStringAsFixed(1)} ${item.unit}';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTokens.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DetailPhotoSection(
                photoPath: item.photoPath,
                accentColor: foreground,
              ),
              const SizedBox(height: AppTokens.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.sm),
                  StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: AppTokens.md),
              Container(
                padding: const EdgeInsets.all(AppTokens.md),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                ),
                child: Row(
                  children: [
                    Icon(Icons.hourglass_bottom_rounded,
                        color: foreground, size: 32),
                    const SizedBox(width: AppTokens.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _countdownHeadline(days, status),
                            style: textTheme.titleMedium?.copyWith(
                              color: foreground,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppTokens.xxs),
                          Text(
                            'Hạn sử dụng: $formattedExpiry',
                            style: textTheme.bodyMedium?.copyWith(
                              color: foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.md),
                  child: Column(
                    children: [
                      _DetailInfoRow(
                        icon: Icons.scale_outlined,
                        label: 'Số lượng',
                        value: qtyText,
                      ),
                      const Divider(height: AppTokens.lg),
                      _DetailInfoRow(
                        icon: Icons.kitchen_outlined,
                        label: 'Nơi bảo quản',
                        value: item.storageLocation.displayName,
                      ),
                      const Divider(height: AppTokens.lg),
                      _DetailInfoRow(
                        icon: Icons.document_scanner_outlined,
                        label: 'Độ tin cậy OCR',
                        value: '${(item.ocrConfidence * 100).round()}%',
                      ),
                      const Divider(height: AppTokens.lg),
                      _DetailInfoRow(
                        icon: Icons.access_time_rounded,
                        label: 'Ngày ghi nhận',
                        value: formattedCreated,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.lg),
              if (!item.isConsumed) ...[
                FilledButton.icon(
                  onPressed: onMarkConsumed,
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Đánh dấu đã dùng'),
                ),
                const SizedBox(height: AppTokens.sm),
              ],
              OutlinedButton.icon(
                onPressed: onDelete,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  side: BorderSide(color: colorScheme.error),
                ),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Xóa thực phẩm'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailPhotoSection extends StatelessWidget {
  final String? photoPath;
  final Color accentColor;

  const _DetailPhotoSection({
    required this.photoPath,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final path = photoPath;
    final hasFile = path != null && path.isNotEmpty && File(path).existsSync();

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: hasFile
            ? Image.file(File(path), fit: BoxFit.cover)
            : Container(
                color: accentColor.withValues(alpha: 0.10),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.image_not_supported_outlined,
                      size: 40,
                      color: accentColor,
                    ),
                    const SizedBox(height: AppTokens.xs),
                    Text(
                      'Chưa có ảnh chụp nhãn',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: accentColor,
                          ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: AppTokens.sm),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: AppTokens.sm),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
