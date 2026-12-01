import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Same look as the web frontend: violet brand color, slate neutrals, rounded
/// 12/16 corners, fonts follow the platform.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? AppColors.slate950 : AppColors.slate50;
    final surface = isDark ? AppColors.slate900 : Colors.white;
    final border = isDark ? AppColors.slate700 : AppColors.slate300;
    final text = isDark ? AppColors.slate100 : AppColors.slate800;

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand600,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.brand600,
      onPrimary: Colors.white,
      surface: surface,
      onSurface: text,
      error: AppColors.rose500,
      outline: border,
      primaryContainer: isDark ? AppColors.slate800 : AppColors.brand50,
      onPrimaryContainer: isDark ? AppColors.brand200 : AppColors.brand700,
    );

    // Web uses Inter (Latin) + Cairo (Arabic). They are not bundled, so the
    // platform font is used unless you add them under `fonts:` in pubspec.
    final base = ThemeData(brightness: brightness)
        .textTheme
        .apply(bodyColor: text, displayColor: text);
    final textTheme = base.copyWith(
      headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      headlineMedium:
          base.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
      titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );

    OutlineInputBorder inputBorder(Color c, [double w = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c, width: w),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: textTheme,
      dividerColor: isDark ? AppColors.slate800 : AppColors.slate200,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: text,
        titleTextStyle: textTheme.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface.withValues(alpha: isDark ? 0.6 : 0.7),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(
          color: isDark ? AppColors.slate300 : AppColors.slate600,
        ),
        border: inputBorder(border),
        enabledBorder: inputBorder(border),
        focusedBorder: inputBorder(AppColors.brand500, 2),
        errorBorder: inputBorder(AppColors.rose500),
        focusedErrorBorder: inputBorder(AppColors.rose500, 2),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(46),
          foregroundColor: text,
          side: BorderSide(color: border),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.brand600,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: border),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface.withValues(alpha: 0.9),
        indicatorColor: isDark ? AppColors.slate800 : AppColors.brand100,
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
