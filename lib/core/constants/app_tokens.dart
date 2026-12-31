import 'package:material_ui/material_ui.dart';

/// Hệ thống Design Tokens chuẩn hóa cho ExpiryEye.
/// Tuân thủ `docs/core-rules/fe-rules.md`.
abstract final class AppTokens {
  // Spacing tokens
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;

  // Border radius tokens
  static const double radiusCard = 12.0;
  static const double radiusSheet = 16.0;
  static const double radiusPill = 999.0;

  // Accessibility touch target (minimum 48x48 dp)
  static const double minTouchTarget = 48.0;

  // Responsive breakpoints
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 900.0;

  // Brand seed color (Fresh Teal-Green inspired by food freshness)
  static const Color brandSeed = Color(0xFF0F766E);

  // Light semantic palette
  static const Color freshLight = Color(0xFF15803D);
  static const Color freshContainerLight = Color(0xFFDCFCE7);
  static const Color expiringSoonLight = Color(0xFFB45309);
  static const Color expiringSoonContainerLight = Color(0xFFFEF3C7);
  static const Color expiredLight = Color(0xFFB91C1C);
  static const Color expiredContainerLight = Color(0xFFFEE2E2);
  static const Color consumedLight = Color(0xFF475569);
  static const Color consumedContainerLight = Color(0xFFF1F5F9);

  // Dark semantic palette
  static const Color freshDark = Color(0xFF4ADE80);
  static const Color freshContainerDark = Color(0xFF14532D);
  static const Color expiringSoonDark = Color(0xFFFBBF24);
  static const Color expiringSoonContainerDark = Color(0xFF78350F);
  static const Color expiredDark = Color(0xFFF87171);
  static const Color expiredContainerDark = Color(0xFF7F1D1D);
  static const Color consumedDark = Color(0xFF94A3B8);
  static const Color consumedContainerDark = Color(0xFF334155);

  /// Tính số cột GridView dựa trên chiều rộng khung nhìn (fe-rules.md).
  static int gridColumnCountForWidth(double width) {
    if (width < mobileBreakpoint) return 1;
    if (width <= tabletBreakpoint) return 2;
    return width > 1200 ? 4 : 3;
  }
}
