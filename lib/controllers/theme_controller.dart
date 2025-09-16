import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/storage_service.dart';

class ThemeController extends GetxController {
  final Rx<ThemeMode> _themeMode = ThemeMode.system.obs;
  static const String _themeModeKey = 'theme_mode';

  ThemeMode get themeMode => _themeMode.value;
  bool get isDarkMode => _themeMode.value == ThemeMode.dark;
  bool get isLightMode => _themeMode.value == ThemeMode.light;
  bool get isSystemMode => _themeMode.value == ThemeMode.system;

  @override
  void onInit() {
    super.onInit();
    _loadThemeMode();
  }

  void _loadThemeMode() {
    try {
      if (StorageService.isReady) {
        final savedTheme = StorageService.getSetting<String>(
          _themeModeKey,
          defaultValue: 'system',
        );
        _themeMode.value = _getThemeModeFromString(savedTheme ?? 'system');
      }
    } catch (e) {
      _themeMode.value = ThemeMode.system;
    }
  }

  Future<void> _saveThemeMode() async {
    try {
      if (StorageService.isReady) {
        await StorageService.saveSetting(
          _themeModeKey,
          _getStringFromThemeMode(_themeMode.value),
        );
      }
    } catch (e) {
      // Theme preference saving error handled silently
    }
  }

  void toggleTheme() {
    if (_themeMode.value == ThemeMode.light) {
      setThemeMode(ThemeMode.dark);
    } else {
      setThemeMode(ThemeMode.light);
    }
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode.value = mode;
    _saveThemeMode();

    Get.changeThemeMode(mode);

    _showThemeChangeSnackbar(mode);
  }

  void setLightTheme() {
    setThemeMode(ThemeMode.light);
  }

  void setDarkTheme() {
    setThemeMode(ThemeMode.dark);
  }

  void setSystemTheme() {
    setThemeMode(ThemeMode.system);
  }

  void _showThemeChangeSnackbar(ThemeMode mode) {
    String message;
    IconData icon;

    switch (mode) {
      case ThemeMode.light:
        message = 'Light mode enabled';
        icon = Icons.light_mode;
        break;
      case ThemeMode.dark:
        message = 'Dark mode enabled';
        icon = Icons.dark_mode;
        break;
      case ThemeMode.system:
        message = 'System theme enabled';
        icon = Icons.settings;
        break;
    }

    Get.snackbar(
      'Theme Changed',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: Get.theme.cardColor.withValues(alpha: 0.9),
      colorText: Get.theme.textTheme.bodyLarge?.color,
      icon: Icon(icon, color: Get.theme.primaryColor),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  String _getStringFromThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  ThemeMode _getThemeModeFromString(String mode) {
    switch (mode.toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  IconData getThemeIcon() {
    switch (_themeMode.value) {
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
      case ThemeMode.system:
        return Icons.settings;
    }
  }

  String getThemeDescription() {
    switch (_themeMode.value) {
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
      case ThemeMode.system:
        return 'System Default';
    }
  }

  void resetTheme() {
    setThemeMode(ThemeMode.system);
  }
}
