import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../features/inventory/domain/entities/food_enums.dart';
import '../../features/inventory/domain/entities/food_item.dart';
import '../constants/app_tokens.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

/// Thẻ hiển thị thực phẩm tái sử dụng cho cả Trang chủ và Kho thực phẩm.
/// Tuân thủ `fe-rules.md`: bo góc 12, không hardcode màu/cỡ chữ, tránh overflow.
class FoodItemCard extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onTap;
  final VoidCallback? onMarkConsumed;

  const FoodItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.onMarkConsumed,
  });

  String _formatCountdown(int days, ExpiryStatus status) {
    if (status == ExpiryStatus.consumed) return 'Đã sử dụng';
    if (days < 0) return 'Quá hạn ${days.abs()} ngày';
    if (days == 0) return 'Hết hạn hôm nay';
    if (days == 1) return 'Còn 1 ngày';
    return 'Còn $days ngày';
  }

  String _formatQuantity(double qty) {
    if (qty == qty.roundToDouble()) {
      return qty.toInt().toString();
    }
    return qty.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final status = item.computeStatus();
    final days = item.daysRemaining();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final statusColors = context.statusColors;
    final formattedDate = DateFormat('dd/MM/yyyy').format(item.expiryDate);

    final Color accentColor = switch (status) {
      ExpiryStatus.fresh => statusColors.fresh,
      ExpiryStatus.expiringSoon => statusColors.expiringSoon,
      ExpiryStatus.expired => statusColors.expired,
      ExpiryStatus.consumed => statusColors.consumed,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _FoodThumbnail(
                photoPath: item.photoPath,
                accentColor: accentColor,
                storageLocation: item.storageLocation,
              ),
              const SizedBox(width: AppTokens.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              decoration: item.isConsumed
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTokens.xs),
                        StatusBadge(
                          status: status,
                          customLabel: _formatCountdown(days, status),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.xxs),
                    Row(
                      children: [
                        Icon(
                          Icons.event_outlined,
                          size: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppTokens.xxs),
                        Expanded(
                          child: Text(
                            'HSD: $formattedDate • ${_formatQuantity(item.quantity)} ${item.unit} • ${item.storageLocation.displayName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onMarkConsumed != null && !item.isConsumed) ...[
                const SizedBox(width: AppTokens.xxs),
                IconButton(
                  onPressed: onMarkConsumed,
                  tooltip: 'Đánh dấu đã dùng',
                  icon: Icon(
                    Icons.check_circle_outline_rounded,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FoodThumbnail extends StatelessWidget {
  final String? photoPath;
  final Color accentColor;
  final StorageLocation storageLocation;

  const _FoodThumbnail({
    required this.photoPath,
    required this.accentColor,
    required this.storageLocation,
  });

  IconData _locationIcon() {
    switch (storageLocation) {
      case StorageLocation.fridge:
        return Icons.kitchen_outlined;
      case StorageLocation.freezer:
        return Icons.ac_unit_rounded;
      case StorageLocation.pantry:
        return Icons.inventory_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = photoPath;
    final hasFile = path != null && path.isNotEmpty && File(path).existsSync();

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.xs),
      child: SizedBox(
        width: 56,
        height: 56,
        child: hasFile
            ? Image.file(
                File(path),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _PlaceholderBox(
                  accentColor: accentColor,
                  icon: _locationIcon(),
                ),
              )
            : _PlaceholderBox(
                accentColor: accentColor,
                icon: _locationIcon(),
              ),
      ),
    );
  }
}

class _PlaceholderBox extends StatelessWidget {
  final Color accentColor;
  final IconData icon;

  const _PlaceholderBox({
    required this.accentColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: accentColor.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Icon(icon, color: accentColor, size: 26),
    );
  }
}
