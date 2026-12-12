// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

abstract final class AppColors {
  static const canvas = Color(0xFF101113);
  static const surface = Color(0xFF1A1C20);
  static const raised = Color(0xFF23262B);
  static const line = Color(0xFF30343A);
  static const text = Color(0xFFF3F2EE);
  static const muted = Color(0xFF96999F);
  static const accent = Color(0xFFB6D6BF);
  static const accentDeep = Color(0xFF263D31);
  static const peach = Color(0xFFE8BDA5);
}

abstract final class AppSpace {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double radius = 24;
  static const double pill = 100;
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.accent,
    brightness: Brightness.dark,
    surface: AppColors.surface,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: scheme.copyWith(
      primary: AppColors.accent,
      onPrimary: AppColors.canvas,
      surface: AppColors.surface,
      onSurface: AppColors.text,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: AppColors.text,
      ),
      headlineSmall: TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: AppColors.text,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      ),
      bodyLarge: TextStyle(fontSize: 15, height: 1.45, color: AppColors.text),
      bodyMedium: TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted),
      labelLarge: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpace.radius),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.accentDeep,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 10,
          color: s.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.raised,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      hintStyle: const TextStyle(color: AppColors.muted),
    ),
  );
}

/// Arabic letters join, and any letter spacing (positive or negative) breaks
/// those joins. Returns [theme] with letter spacing set to 0 on every text
/// style, used when the interface is in Arabic.
ThemeData withoutLetterSpacing(ThemeData theme) {
  TextTheme zero(TextTheme t) => t.copyWith(
    displayLarge: _zeroSpacing(t.displayLarge),
    displayMedium: _zeroSpacing(t.displayMedium),
    displaySmall: _zeroSpacing(t.displaySmall),
    headlineLarge: _zeroSpacing(t.headlineLarge),
    headlineMedium: _zeroSpacing(t.headlineMedium),
    headlineSmall: _zeroSpacing(t.headlineSmall),
    titleLarge: _zeroSpacing(t.titleLarge),
    titleMedium: _zeroSpacing(t.titleMedium),
    titleSmall: _zeroSpacing(t.titleSmall),
    bodyLarge: _zeroSpacing(t.bodyLarge),
    bodyMedium: _zeroSpacing(t.bodyMedium),
    bodySmall: _zeroSpacing(t.bodySmall),
    labelLarge: _zeroSpacing(t.labelLarge),
    labelMedium: _zeroSpacing(t.labelMedium),
    labelSmall: _zeroSpacing(t.labelSmall),
  );
  return theme.copyWith(
    textTheme: zero(theme.textTheme),
    primaryTextTheme: zero(theme.primaryTextTheme),
  );
}

TextStyle _zeroSpacing(TextStyle? style) =>
    (style ?? const TextStyle()).copyWith(letterSpacing: 0);
