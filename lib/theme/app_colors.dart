import 'package:flutter/material.dart';
import 'theme_controller.dart';

/// Central design tokens and color palette reflecting Stark Group's
/// Professional Automotive + Hybrid Layered visual style across 4 themes.
class AppColors {
  // Brand & Action Colors
  static Color primaryAction = const Color(0xFF168C91);
  static Color primaryActionHover = const Color(0xFF1E9FA5);
  static Color primaryActionDark = const Color(0xFF116F73);
  static Color get primary => primaryAction;

  // Dark Surfacing & Panels (Sidebar, dark containers)
  static Color deepNavy = const Color(0xFF172633);
  static Color steelBlue = const Color(0xFF243746);
  static Color darkBorder = const Color(0xFF2E4557);

  // Workspace & Hybrid Layered Surfacing
  static Color background = const Color(0xFFF3F6F8);
  static Color surface = Colors.white;
  static Color surfaceVariant = const Color(0xFFEBF0F4);
  static Color surfaceHighlight = const Color(0xFFF0F5F8);
  static Color border = const Color(0xFFD6DFE6);
  static Color borderStrong = const Color(0xFFB5C3CF);
  static Color divider = const Color(0xFFE2E9EF);

  // Typography
  static Color textPrimary = const Color(0xFF111E29);
  static Color textSecondary = const Color(0xFF566A7A);
  static Color textMuted = const Color(0xFF8699A8);
  static Color textLight = const Color(0xFFF1F5F8);
  static Color textLightSecondary = const Color(0xFFA5B7C6);

  // Operational Status colors
  static Color statusActiveText = const Color(0xFF39A879);
  static Color statusActiveBg = const Color(0x1F39A879);
  static Color statusActiveDot = const Color(0xFF39A879);

  static Color statusMaintenanceText = const Color(0xFFE2A84A);
  static Color statusMaintenanceBg = const Color(0x22E2A84A);
  static Color statusMaintenanceDot = const Color(0xFFE2A84A);

  static Color statusInactiveText = const Color(0xFF728493);
  static Color statusInactiveBg = const Color(0x1F728493);
  static Color statusInactiveDot = const Color(0xFF90A1AF);

  // Alert & Destructive
  static Color error = const Color(0xFFE56B70);
  static Color errorBg = const Color(0x20E56B70);
  static Color warning = const Color(0xFFE2A84A);

  // Backward compatibility alias
  static Color get starkOrange => primaryAction;
  static Color get starkOrangeHover => primaryActionHover;
  static Color get starkOrangeSoft => primaryAction.withValues(alpha: 0.1);

  static void applyTheme(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.navyBlue:
        primaryAction = const Color(0xFF168C91);
        primaryActionHover = const Color(0xFF1E9FA5);
        primaryActionDark = const Color(0xFF116F73);
        deepNavy = const Color(0xFF172633);
        steelBlue = const Color(0xFF243746);
        darkBorder = const Color(0xFF2E4557);
        background = const Color(0xFFF3F6F8);
        surface = Colors.white;
        surfaceVariant = const Color(0xFFEBF0F4);
        surfaceHighlight = const Color(0xFFF0F5F8);
        border = const Color(0xFFD6DFE6);
        borderStrong = const Color(0xFFB5C3CF);
        divider = const Color(0xFFE2E9EF);
        textPrimary = const Color(0xFF111E29);
        textSecondary = const Color(0xFF566A7A);
        textMuted = const Color(0xFF8699A8);
        textLight = const Color(0xFFF1F5F8);
        textLightSecondary = const Color(0xFFA5B7C6);
        break;

      case AppThemeMode.day:
        primaryAction = const Color(0xFF1D6FA5);
        primaryActionHover = const Color(0xFF2582BF);
        primaryActionDark = const Color(0xFF155782);
        deepNavy = const Color(0xFFE9EEF4);
        steelBlue = const Color(0xFFDCE4EE);
        darkBorder = const Color(0xFFCBD5E1);
        background = const Color(0xFFF4F6F9);
        surface = const Color(0xFFFFFFFF);
        surfaceVariant = const Color(0xFFE9EEF4);
        surfaceHighlight = const Color(0xFFF1F5F9);
        border = const Color(0xFFD6DEE8);
        borderStrong = const Color(0xFFB4C1D0);
        divider = const Color(0xFFE2E8F0);
        textPrimary = const Color(0xFF18222D);
        textSecondary = const Color(0xFF4F5E6E);
        textMuted = const Color(0xFF7B8A99);
        textLight = const Color(0xFF18222D);
        textLightSecondary = const Color(0xFF4F5E6E);
        break;

      case AppThemeMode.night:
        primaryAction = const Color(0xFF29A8AF);
        primaryActionHover = const Color(0xFF37BCC3);
        primaryActionDark = const Color(0xFF1D848A);
        deepNavy = const Color(0xFF131920);
        steelBlue = const Color(0xFF1D2631);
        darkBorder = const Color(0xFF2A3644);
        background = const Color(0xFF12161C);
        surface = const Color(0xFF1B222C);
        surfaceVariant = const Color(0xFF222B37);
        surfaceHighlight = const Color(0xFF26303D);
        border = const Color(0xFF2B3645);
        borderStrong = const Color(0xFF3C4A5C);
        divider = const Color(0xFF252F3D);
        textPrimary = const Color(0xFFE6EDF3);
        textSecondary = const Color(0xFF9FB0C0);
        textMuted = const Color(0xFF708294);
        textLight = const Color(0xFFF1F5F8);
        textLightSecondary = const Color(0xFFA5B7C6);
        break;

      case AppThemeMode.purple:
        primaryAction = const Color(0xFF6E56CF);
        primaryActionHover = const Color(0xFF7E67DB);
        primaryActionDark = const Color(0xFF5741B0);
        deepNavy = const Color(0xFF22183A);
        steelBlue = const Color(0xFF322452);
        darkBorder = const Color(0xFF473570);
        background = const Color(0xFFECE6F8);
        surface = const Color(0xFFF7F4FC);
        surfaceVariant = const Color(0xFFE2D9F3);
        surfaceHighlight = const Color(0xFFEDE7F8);
        border = const Color(0xFFCFC3E8);
        borderStrong = const Color(0xFFB3A1D9);
        divider = const Color(0xFFDCD2F0);
        textPrimary = const Color(0xFF1D1530);
        textSecondary = const Color(0xFF574B75);
        textMuted = const Color(0xFF8478A3);
        textLight = const Color(0xFFF5F2FC);
        textLightSecondary = const Color(0xFFC4B8E0);
        break;
    }
  }
}
