import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../lib/core/constants/theme_constants.dart';

class AppTheme {
  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: ThemeConstants.primaryColor,
        brightness: Brightness.light,
        primary: ThemeConstants.primaryColor,
        secondary: ThemeConstants.secondaryColor,
        surface: ThemeConstants.lightSurface,
        background: ThemeConstants.lightBackground,
        error: ThemeConstants.errorColor,
      ),
      scaffoldBackgroundColor: ThemeConstants.lightBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: ThemeConstants.lightSurface,
        foregroundColor: ThemeConstants.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: ThemeConstants.fontLG,
          fontWeight: FontWeight.w600,
          color: ThemeConstants.textPrimary,
        ),
      ),
      cardTheme: CardTheme(
        color: ThemeConstants.lightCardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeConstants.radiusMD),
          side: const BorderSide(color: Color(0xFFE8ECF0), width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ThemeConstants.lightSurface,
        elevation: 0,
        indicatorColor: ThemeConstants.primaryColor.withOpacity(0.12),
        labelTextStyle: MaterialStateProperty.all(
          const TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ),
      textTheme: _textTheme(Brightness.light),
      inputDecorationTheme: _inputDecoration(Brightness.light),
      elevatedButtonTheme: _elevatedButton(),
      filledButtonTheme: _filledButton(),
      outlinedButtonTheme: _outlinedButton(),
      chipTheme: _chipTheme(Brightness.light),
      dividerTheme: const DividerThemeData(color: Color(0xFFE8ECF0), thickness: 1),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: ThemeConstants.primaryColor,
        brightness: Brightness.dark,
        primary: ThemeConstants.primaryLight,
        secondary: ThemeConstants.accentColor,
        surface: ThemeConstants.darkSurface,
        background: ThemeConstants.darkBackground,
        error: ThemeConstants.errorColor,
      ),
      scaffoldBackgroundColor: ThemeConstants.darkBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: ThemeConstants.darkSurface,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: ThemeConstants.fontLG,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      cardTheme: CardTheme(
        color: ThemeConstants.darkCardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeConstants.radiusMD),
          side: BorderSide(color: Colors.white.withOpacity(0.07), width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ThemeConstants.darkSurface,
        elevation: 0,
        indicatorColor: ThemeConstants.primaryLight.withOpacity(0.2),
        labelTextStyle: MaterialStateProperty.all(
          const TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ),
      textTheme: _textTheme(Brightness.dark),
      inputDecorationTheme: _inputDecoration(Brightness.dark),
      elevatedButtonTheme: _elevatedButton(),
      filledButtonTheme: _filledButton(),
      outlinedButtonTheme: _outlinedButton(),
      chipTheme: _chipTheme(Brightness.dark),
      dividerTheme: DividerThemeData(color: Colors.white.withOpacity(0.08), thickness: 1),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  static TextTheme _textTheme(Brightness brightness) {
    final color = brightness == Brightness.light ? ThemeConstants.textPrimary : Colors.white;
    final secondaryColor = brightness == Brightness.light
        ? ThemeConstants.textSecondary
        : Colors.white60;
    return TextTheme(
      displayLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, color: color),
      displayMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, color: color),
      displaySmall: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: color),
      headlineLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: color),
      headlineMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: color),
      headlineSmall: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: color),
      titleLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: color),
      titleMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500, color: color),
      titleSmall: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500, color: color),
      bodyLarge: TextStyle(fontFamily: 'Inter', color: color),
      bodyMedium: TextStyle(fontFamily: 'Inter', color: secondaryColor),
      bodySmall: TextStyle(fontFamily: 'Inter', color: secondaryColor),
      labelLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: color),
      labelMedium: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500, color: color),
      labelSmall: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500, color: secondaryColor),
    );
  }

  static InputDecorationTheme _inputDecoration(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return InputDecorationTheme(
      filled: true,
      fillColor: isDark ? const Color(0xFF2A2D3E) : const Color(0xFFF5F7FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(ThemeConstants.radiusMD),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(ThemeConstants.radiusMD),
        borderSide: BorderSide(
          color: isDark ? Colors.white12 : const Color(0xFFE8ECF0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(ThemeConstants.radiusMD),
        borderSide: BorderSide(
          color: ThemeConstants.primaryColor,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(ThemeConstants.radiusMD),
        borderSide: const BorderSide(color: ThemeConstants.errorColor),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: TextStyle(
        fontFamily: 'Inter',
        color: isDark ? Colors.white38 : ThemeConstants.textDisabled,
      ),
    );
  }

  static ElevatedButtonThemeData _elevatedButton() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ThemeConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeConstants.radiusMD),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    );
  }

  static FilledButtonThemeData _filledButton() {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeConstants.radiusMD),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedButton() {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ThemeConstants.radiusMD),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    );
  }

  static ChipThemeData _chipTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ThemeConstants.radiusFull),
      ),
      backgroundColor: isDark ? const Color(0xFF2A2D3E) : const Color(0xFFF0F3F7),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      labelStyle: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w500,
        fontSize: 12,
        color: isDark ? Colors.white70 : ThemeConstants.textSecondary,
      ),
    );
  }
}
