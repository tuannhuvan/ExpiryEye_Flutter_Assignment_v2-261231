import 'package:material_ui/material_ui.dart';

import '../../features/inventory/domain/entities/food_enums.dart';
import '../constants/app_tokens.dart';
import '../theme/app_theme.dart';

/// Nhãn trạng thái hạn sử dụng sử dụng bảng màu ngữ nghĩa từ `AppTheme`.
class StatusBadge extends StatelessWidget {
  final ExpiryStatus status;
  final String? customLabel;

  const StatusBadge({
    super.key,
    required this.status,
    this.customLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.statusColors;
    final textTheme = Theme.of(context).textTheme;

    final (Color foreground, Color background, IconData icon) = switch (status) {
      ExpiryStatus.fresh => (
          colors.fresh,
          colors.freshContainer,
          Icons.check_circle_outline_rounded,
        ),
      ExpiryStatus.expiringSoon => (
          colors.expiringSoon,
          colors.expiringSoonContainer,
          Icons.schedule_rounded,
        ),
      ExpiryStatus.expired => (
          colors.expired,
          colors.expiredContainer,
          Icons.error_outline_rounded,
        ),
      ExpiryStatus.consumed => (
          colors.consumed,
          colors.consumedContainer,
          Icons.task_alt_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.xs + 2,
        vertical: AppTokens.xxs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: AppTokens.xxs),
          Flexible(
            child: Text(
              customLabel ?? status.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
