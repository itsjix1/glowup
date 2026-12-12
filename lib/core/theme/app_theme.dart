import 'package:material_ui/material_ui.dart';

/// Color tokens. Contrast (WCAG 2.x) of the pairs the app uses:
/// text on canvas 13.6, surface 11.2, raised 9.3; muted on canvas 6.6,
/// surface 5.4, raised 4.5; accent on canvas 5.9, surface 4.9;
/// onPastel on every pastel 9.5 or more, on accent 5.9, on white 15.0;
/// onPastelMuted on every pastel 5.2 or more.
/// Accent is not used for text on [raised], and [accentDeep] is used only for
/// icons and graphics (3:1 or more) on pastels, never for text.
abstract final class AppColors {
  static const canvas = Color(0xFF2B2433);
  static const surface = Color(0xFF3A3144);
  static const raised = Color(0xFF463D51);
  static const line = Color(0xFF54495F);
  static const text = Color(0xFFF7F2FA);
  static const muted = Color(0xFFB3A8BD);

  static const onPastel = Color(0xFF2B2433);
  static const onPastelMuted = Color(0xFF564B60);
  static const lavender = Color(0xFFD7D2EC);
  static const mint = Color(0xFFCFE3DC);
  static const cream = Color(0xFFEFE6DA);
  static const peach = Color(0xFFE8C9A8);

  static const accent = Color(0xFFC99A6B);
  static const accentDeep = Color(0xFF8D633B);
  static const white = Color(0xFFFFFFFF);

  /// Soft shadow under floating elements.
  static const shadow = Color(0x59150F1A);

  /// Transparent version of [canvas], for fills that should not show.
  static const clear = Color(0x002B2433);
}

abstract final class AppSpace {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double page = 20;
  static const double lg = 24;
  static const double xl = 32;

  /// Space between the last item of a page and the floating navigation bar.
  static const double pageBottom = 32;
}

abstract final class AppRadius {
  static const double card = 28;
  static const double tile = 22;
  static const double sheet = 32;
  static const double input = 18;
  static const double badge = 16;
  static const double pill = 100;
}

abstract final class AppFonts {
  static const latin = 'PlusJakartaSans';
  static const arabic = 'IBMPlexSansArabic';
}

/// Card backgrounds. Text on a pastel card uses [AppColors.onPastel].
enum CardTone { surface, lavender, mint, cream, peach }

extension CardToneColors on CardTone {
  bool get isPastel => this != CardTone.surface;

  Color get background => switch (this) {
    CardTone.surface => AppColors.surface,
    CardTone.lavender => AppColors.lavender,
    CardTone.mint => AppColors.mint,
    CardTone.cream => AppColors.cream,
    CardTone.peach => AppColors.peach,
  };

  /// Main text and icon color on this background.
  Color get foreground => isPastel ? AppColors.onPastel : AppColors.text;

  /// Secondary text on this background.
  Color get foregroundMuted =>
      isPastel ? AppColors.onPastelMuted : AppColors.muted;
}

ThemeData buildAppTheme({bool arabic = false}) {
  final family = arabic ? AppFonts.arabic : AppFonts.latin;
  final fallback = [arabic ? AppFonts.latin : AppFonts.arabic];
  double track(double value) => arabic ? 0 : value;

  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.accent,
        onPrimary: AppColors.onPastel,
        primaryContainer: AppColors.accentDeep,
        onPrimaryContainer: AppColors.text,
        secondary: AppColors.lavender,
        onSecondary: AppColors.onPastel,
        secondaryContainer: AppColors.raised,
        onSecondaryContainer: AppColors.text,
        tertiary: AppColors.mint,
        onTertiary: AppColors.onPastel,
        error: AppColors.peach,
        onError: AppColors.onPastel,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        onSurfaceVariant: AppColors.muted,
        surfaceDim: AppColors.canvas,
        surfaceBright: AppColors.raised,
        surfaceContainerLowest: AppColors.canvas,
        surfaceContainerLow: AppColors.surface,
        surfaceContainer: AppColors.surface,
        surfaceContainerHigh: AppColors.surface,
        surfaceContainerHighest: AppColors.raised,
        outline: AppColors.muted,
        outlineVariant: AppColors.line,
        inverseSurface: AppColors.cream,
        onInverseSurface: AppColors.onPastel,
        inversePrimary: AppColors.accentDeep,
        shadow: AppColors.shadow,
        scrim: AppColors.shadow,
      );

  final textTheme = TextTheme(
    headlineMedium: TextStyle(
      fontSize: 30,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: track(-0.6),
      color: AppColors.text,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      height: 1.25,
      fontWeight: FontWeight.w700,
      letterSpacing: track(-0.3),
      color: AppColors.text,
    ),
    titleLarge: TextStyle(
      fontSize: 19,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: track(-0.1),
      color: AppColors.text,
    ),
    titleMedium: const TextStyle(
      fontSize: 16,
      height: 1.35,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: AppColors.text,
    ),
    titleSmall: const TextStyle(
      fontSize: 14,
      height: 1.35,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: AppColors.text,
    ),
    bodyLarge: const TextStyle(
      fontSize: 15,
      height: 1.5,
      letterSpacing: 0,
      color: AppColors.text,
    ),
    bodyMedium: const TextStyle(
      fontSize: 14,
      height: 1.45,
      letterSpacing: 0,
      color: AppColors.text,
    ),
    bodySmall: const TextStyle(
      fontSize: 12,
      height: 1.45,
      letterSpacing: 0,
      color: AppColors.muted,
    ),
    labelLarge: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    labelMedium: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: track(1.2),
      color: AppColors.muted,
    ),
  ).apply(fontFamily: family, fontFamilyFallback: fallback);

  const pill = StadiumBorder();
  final buttonText = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: family,
    fontFamilyFallback: fallback,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.canvas,
    canvasColor: AppColors.canvas,
    dividerColor: AppColors.line,
    splashFactory: InkSparkle.splashFactory,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    iconTheme: const IconThemeData(color: AppColors.text),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: AppColors.clear,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
      ),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      shape: pill,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.xxs,
        vertical: AppSpace.xxs,
      ),
      color: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.white
            : AppColors.clear,
      ),
      side: WidgetStateBorderSide.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? BorderSide.none
            : const BorderSide(color: AppColors.line),
      ),
      labelStyle: TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: AppColors.muted,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(pill),
        side: const WidgetStatePropertyAll(BorderSide(color: AppColors.line)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.white
              : AppColors.clear,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.onPastel
              : AppColors.muted,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onPastel,
        disabledBackgroundColor: AppColors.raised,
        disabledForegroundColor: AppColors.muted,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
        shape: pill,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
        shape: pill,
        textStyle: buttonText.copyWith(fontSize: 14),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.clear,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
      ),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyMedium,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      modalBackgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.clear,
      showDragHandle: true,
      dragHandleColor: AppColors.line,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.cream,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.onPastel,
        fontWeight: FontWeight.w500,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.input)),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.accent,
      textColor: AppColors.text,
      minVerticalPadding: AppSpace.sm,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.tile)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.white
            : AppColors.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.accent
            : AppColors.raised,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.accent
            : AppColors.muted,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
      linearTrackColor: AppColors.raised,
      circularTrackColor: AppColors.raised,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.clear,
      elevation: 0,
      height: 68,
      indicatorColor: AppColors.white,
      indicatorShape: pill,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 22,
          color: s.contains(WidgetState.selected)
              ? AppColors.onPastel
              : AppColors.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: 11,
          letterSpacing: 0,
          fontWeight: FontWeight.w600,
          color: s.contains(WidgetState.selected)
              ? AppColors.text
              : AppColors.muted,
        ),
      ),
    ),
    dropdownMenuTheme: const DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.raised),
      ),
    ),
    popupMenuTheme: const PopupMenuThemeData(color: AppColors.raised),
    timePickerTheme: const TimePickerThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.raised,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.md,
      ),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.input)),
        borderSide: BorderSide.none,
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.input)),
        borderSide: BorderSide.none,
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.input)),
        borderSide: BorderSide(color: AppColors.accent, width: 1.5),
      ),
      hintStyle: TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback,
        color: AppColors.muted,
        letterSpacing: 0,
      ),
      prefixIconColor: AppColors.muted,
    ),
  );
}
