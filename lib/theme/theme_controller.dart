import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'app_colors.dart';

/// Supported application-wide themes.
enum AppThemeMode {
  navyBlue('navy_blue', 'Navy Blue', Icons.anchor_outlined),
  day('day', 'Day Mode', Icons.light_mode_outlined),
  night('night', 'Night Mode', Icons.dark_mode_outlined),
  purple('purple', 'Purple Mode', Icons.palette_outlined);

  final String storageKey;
  final String label;
  final IconData icon;

  const AppThemeMode(this.storageKey, this.label, this.icon);

  static AppThemeMode fromStorageKey(String? key) {
    for (final mode in AppThemeMode.values) {
      if (mode.storageKey == key) return mode;
    }
    return AppThemeMode.navyBlue;
  }
}

/// Manages the active application theme and persists user selection locally.
class ThemeController extends ChangeNotifier {
  static const String _themeStorageKey = 'vms_selected_theme';
  static final ThemeController instance = ThemeController._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  AppThemeMode _currentMode = AppThemeMode.navyBlue;

  ThemeController._();

  AppThemeMode get currentMode => _currentMode;

  /// Loads the saved theme from local storage. Defaults to [AppThemeMode.navyBlue].
  Future<void> loadTheme() async {
    try {
      final saved = await _storage.read(key: _themeStorageKey);
      final mode = AppThemeMode.fromStorageKey(saved);
      _currentMode = mode;
      AppColors.applyTheme(mode);
      notifyListeners();
    } catch (_) {
      _currentMode = AppThemeMode.navyBlue;
      AppColors.applyTheme(_currentMode);
    }
  }

  /// Updates the active theme, applies its color palette, and persists it locally.
  Future<void> setTheme(AppThemeMode mode) async {
    if (_currentMode == mode) return;
    _currentMode = mode;
    AppColors.applyTheme(mode);
    notifyListeners();
    try {
      await _storage.write(key: _themeStorageKey, value: mode.storageKey);
    } catch (_) {
      // Ignore storage write failures in restricted environments.
    }
  }
}
