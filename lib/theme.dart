import 'package:flutter/material.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(
    ColorScheme.fromSeed(seedColor: _accent).copyWith(
      primary: const Color(0xFF1F3F66),
      onPrimary: const Color(0xFFFFFFFF),
      surface: const Color(0xFFFCFBF9),
      onSurface: const Color(0xFF0E0E0D),
      onSurfaceVariant: const Color(0xFF45443F),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF4F3F0),
      surfaceContainer: const Color(0xFFEDECE8),
      surfaceContainerHigh: const Color(0xFFF6F5F2),
      surfaceContainerHighest: const Color(0xFFE2E0DB),
      outline: const Color(0xFF6E6C66),
      outlineVariant: const Color(0xFFC6C3BC),
    ),
  );

  static final ThemeData dark = _build(
    ColorScheme.fromSeed(
      seedColor: _accent,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFB4D0FF),
      onPrimary: const Color(0xFF0A1F3D),
      surface: const Color(0xFF0E0E0D),
      onSurface: const Color(0xFFF5F3EE),
      onSurfaceVariant: const Color(0xFFC2BFB8),
      surfaceContainerLowest: const Color(0xFF080808),
      surfaceContainerLow: const Color(0xFF181817),
      surfaceContainer: const Color(0xFF1D1D1C),
      surfaceContainerHigh: const Color(0xFF222220),
      surfaceContainerHighest: const Color(0xFF34332F),
      outline: const Color(0xFF8E8C85),
      outlineVariant: const Color(0xFF4A4843),
    ),
  );

  static const _accent = Color(0xFF3D5A80);
  static const _small = BorderRadius.all(Radius.circular(8));
  static const _large = BorderRadius.all(Radius.circular(16));

  static ThemeData _build(ColorScheme colors) {
    final base = ThemeData(colorScheme: colors, fontFamily: 'Inter');
    final text = Typography.englishLike2021.merge(base.textTheme);
    const smallShape = RoundedRectangleBorder(borderRadius: _small);
    final buttonText = text.labelLarge!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    return base.copyWith(
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge!.copyWith(
          color: colors.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        elevation: 0,
        backgroundColor: colors.surface,
        indicatorColor: colors.onSurface,
        indicatorShape: smallShape,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium!.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.onSurface
                : colors.onSurfaceVariant,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? colors.surface
                : colors.onSurfaceVariant,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: _large),
        titleTextStyle: text.titleLarge!.copyWith(
          color: colors.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      popupMenuTheme: const PopupMenuThemeData(
        shape: RoundedRectangleBorder(borderRadius: _small),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: _small),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 2,
        highlightElevation: 4,
        shape: const RoundedRectangleBorder(borderRadius: _large),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: smallShape,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: smallShape,
          minimumSize: const Size(64, 48),
          textStyle: buttonText,
          side: BorderSide(color: colors.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: smallShape,
          minimumSize: const Size(48, 48),
          textStyle: buttonText,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: smallShape,
        side: BorderSide(color: colors.outline),
        labelStyle: text.labelLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        labelStyle: text.bodyLarge!.copyWith(color: colors.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: _small,
          borderSide: BorderSide(color: colors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: _small,
          borderSide: BorderSide(color: colors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: _small,
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.onSurface,
        titleTextStyle: text.bodyLarge!.copyWith(
          color: colors.onSurface,
          fontWeight: FontWeight.w500,
        ),
        subtitleTextStyle: text.bodyMedium!.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: Colors.transparent,
      ),
    );
  }
}
