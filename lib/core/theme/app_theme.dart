import 'package:material_ui/material_ui.dart';

import '../constants/app_tokens.dart';

/// ThemeExtension cung cấp bảng màu ngữ nghĩa cho các trạng thái hạn sử dụng
/// để UI tuyệt đối không hardcode mã màu.
@immutable
class ExpiryStatusColors extends ThemeExtension<ExpiryStatusColors> {
  final Color fresh;
  final Color freshContainer;
  final Color expiringSoon;
  final Color expiringSoonContainer;
  final Color expired;
  final Color expiredContainer;
  final Color consumed;
  final Color consumedContainer;

  const ExpiryStatusColors({
    required this.fresh,
    required this.freshContainer,
    required this.expiringSoon,
    required this.expiringSoonContainer,
    required this.expired,
    required this.expiredContainer,
    required this.consumed,
    required this.consumedContainer,
  });

  static const ExpiryStatusColors light = ExpiryStatusColors(
    fresh: AppTokens.freshLight,
    freshContainer: AppTokens.freshContainerLight,
    expiringSoon: AppTokens.expiringSoonLight,
    expiringSoonContainer: AppTokens.expiringSoonContainerLight,
    expired: AppTokens.expiredLight,
    expiredContainer: AppTokens.expiredContainerLight,
    consumed: AppTokens.consumedLight,
    consumedContainer: AppTokens.consumedContainerLight,
  );

  static const ExpiryStatusColors dark = ExpiryStatusColors(
    fresh: AppTokens.freshDark,
    freshContainer: AppTokens.freshContainerDark,
    expiringSoon: AppTokens.expiringSoonDark,
    expiringSoonContainer: AppTokens.expiringSoonContainerDark,
    expired: AppTokens.expiredDark,
    expiredContainer: AppTokens.expiredContainerDark,
    consumed: AppTokens.consumedDark,
    consumedContainer: AppTokens.consumedContainerDark,
  );

  @override
  ExpiryStatusColors copyWith({
    Color? fresh,
    Color? freshContainer,
    Color? expiringSoon,
    Color? expiringSoonContainer,
    Color? expired,
    Color? expiredContainer,
    Color? consumed,
    Color? consumedContainer,
  }) {
    return ExpiryStatusColors(
      fresh: fresh ?? this.fresh,
      freshContainer: freshContainer ?? this.freshContainer,
      expiringSoon: expiringSoon ?? this.expiringSoon,
      expiringSoonContainer:
          expiringSoonContainer ?? this.expiringSoonContainer,
      expired: expired ?? this.expired,
      expiredContainer: expiredContainer ?? this.expiredContainer,
      consumed: consumed ?? this.consumed,
      consumedContainer: consumedContainer ?? this.consumedContainer,
    );
  }

  @override
  ExpiryStatusColors lerp(ExpiryStatusColors? other, double t) {
    if (other is! ExpiryStatusColors) return this;
    return ExpiryStatusColors(
      fresh: Color.lerp(fresh, other.fresh, t) ?? fresh,
      freshContainer:
          Color.lerp(freshContainer, other.freshContainer, t) ?? freshContainer,
      expiringSoon:
          Color.lerp(expiringSoon, other.expiringSoon, t) ?? expiringSoon,
      expiringSoonContainer: Color.lerp(
            expiringSoonContainer,
            other.expiringSoonContainer,
            t,
          ) ??
          expiringSoonContainer,
      expired: Color.lerp(expired, other.expired, t) ?? expired,
      expiredContainer:
          Color.lerp(expiredContainer, other.expiredContainer, t) ??
              expiredContainer,
      consumed: Color.lerp(consumed, other.consumed, t) ?? consumed,
      consumedContainer:
          Color.lerp(consumedContainer, other.consumedContainer, t) ??
              consumedContainer,
    );
  }
}

/// Cấu hình LightTheme & DarkTheme chuẩn Material 3 cho ExpiryEye.
abstract final class AppTheme {
  static ThemeData light() => _buildTheme(Brightness.light);

  static ThemeData dark() => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppTokens.brandSeed,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      extensions: <ThemeExtension<dynamic>>[
        isDark ? ExpiryStatusColors.dark : ExpiryStatusColors.light,
      ],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSheet),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radiusSheet),
          ),
        ),
        backgroundColor: colorScheme.surface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.md,
          vertical: AppTokens.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppTokens.minTouchTarget,
            AppTokens.minTouchTarget,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
      ),
    );
  }
}

extension ExpiryThemeContextX on BuildContext {
  ExpiryStatusColors get statusColors =>
      Theme.of(this).extension<ExpiryStatusColors>() ??
      ExpiryStatusColors.light;
}
