import 'package:flutter/material.dart';
import '../services/local_cache_service.dart';

class ThemeProvider extends ChangeNotifier {
  final LocalCacheService _cacheService;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeProvider({LocalCacheService? cacheService})
      : _cacheService = cacheService ?? LocalCacheService() {
    _loadSavedTheme();
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> _loadSavedTheme() async {
    final isDark = await _cacheService.loadDarkMode();
    if (isDark != null) {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    }
  }

  Future<void> toggleTheme(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _cacheService.saveDarkMode(isDark);
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }
}
