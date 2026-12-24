import 'package:material_ui/material_ui.dart';

/// Brand palette: deep herb green with a warm saffron accent.
abstract final class AppColors {
  static const brand = Color(0xFF16664A);
  static const accent = Color(0xFFF2A93B);
  static const success = Color(0xFF1E8E5A);
  static const warning = Color(0xFFB7791F);
  static const danger = Color(0xFFC0392B);
  static const muted = Color(0xFF6B7280);
}

abstract final class AppTheme {
  static ThemeData light() =>
      _build(ColorScheme.fromSeed(seedColor: AppColors.brand, primary: AppColors.brand, secondary: AppColors.accent, surface: const Color(0xFFFBFAF7)));

  static ThemeData dark() => _build(ColorScheme.fromSeed(seedColor: AppColors.brand, brightness: Brightness.dark, secondary: AppColors.accent));

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final radius = BorderRadius.circular(16);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(backgroundColor: scheme.surface, foregroundColor: scheme.onSurface, elevation: 0, scrolledUnderElevation: 1, centerTitle: false),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      chipTheme: base.chipTheme.copyWith(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      navigationBarTheme: NavigationBarThemeData(indicatorColor: scheme.primaryContainer, labelBehavior: NavigationDestinationLabelBehavior.alwaysShow),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
