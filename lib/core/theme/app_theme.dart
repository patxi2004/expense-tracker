import 'package:flutter/material.dart';
import 'package:expense_tracker/core/theme/neumorphic.dart';

class AppTheme {
  static ThemeData getTheme(bool isDark) {
    NeumorphicTheme.isDark = isDark;
    return ThemeData(
      primaryColor: NeumorphicTheme.accent,
      scaffoldBackgroundColor: NeumorphicTheme.baseColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: NeumorphicTheme.accent,
        brightness: isDark ? Brightness.dark : Brightness.light,
        background: NeumorphicTheme.baseColor,
        surface: NeumorphicTheme.baseColor,
        onSurface: NeumorphicTheme.textColor,
        onBackground: NeumorphicTheme.textColor,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: NeumorphicTheme.baseColor,
        foregroundColor: NeumorphicTheme.textColor,
        iconTheme: IconThemeData(color: NeumorphicTheme.textColor),
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: NeumorphicTheme.textColor),
        bodyMedium: TextStyle(color: NeumorphicTheme.textColor),
        titleLarge: TextStyle(color: NeumorphicTheme.textColor),
        titleMedium: TextStyle(color: NeumorphicTheme.subtitleColor),
      ),
      iconTheme: IconThemeData(color: NeumorphicTheme.textColor),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: NeumorphicTheme.baseColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NeumorphicTheme.baseColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: NeumorphicTheme.accent.withOpacity(0.5)),
        ),
        labelStyle: TextStyle(color: NeumorphicTheme.subtitleColor),
      ),
      dividerTheme: DividerThemeData(
        color: NeumorphicTheme.darkShadow,
        thickness: 0.5,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? NeumorphicTheme.darkBaseColor : NeumorphicTheme.lightBaseColor,
        contentTextStyle: TextStyle(color: NeumorphicTheme.textColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
