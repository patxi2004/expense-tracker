import 'package:flutter/material.dart';
import 'package:expense_tracker/core/theme/neumorphic.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDark = false;

  bool get isDark => _isDark;

  ThemeProvider() {
    // Initialize with system preference
    _isDark = WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
    NeumorphicTheme.isDark = _isDark;
  }

  void toggleTheme() {
    _isDark = !_isDark;
    NeumorphicTheme.isDark = _isDark;
    notifyListeners();
  }

  void setDarkMode(bool isDark) {
    _isDark = isDark;
    NeumorphicTheme.isDark = isDark;
    notifyListeners();
  }
}