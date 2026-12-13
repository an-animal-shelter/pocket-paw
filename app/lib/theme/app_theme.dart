import 'package:material_ui/material_ui.dart';

/// Palette from the Pocket Paw design.
abstract final class AppColors {
  static const cream = Color(0xFFFAF6F0); // screen background
  static const terracotta = Color(0xFFE07A5F); // primary actions, "hungry"
  static const sand = Color(0xFFF0E7DB); // cards, rings, chips
  static const sage = Color(0xFF81B29A); // health, "needs meds", success
  static const honey = Color(0xFFF2CC8F); // mood, "feeling playful"
  static const ink = Color(0xFF2D2926); // main text, dark buttons
  static const stone = Color(0xFF7A726B); // secondary text
  static const white = Color(0xFFFFFFFF);
}

abstract final class AppTheme {
  static const fontFamily = 'Nunito';

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.terracotta,
      onPrimary: AppColors.white,
      secondary: AppColors.sage,
      onSecondary: AppColors.white,
      tertiary: AppColors.honey,
      onTertiary: AppColors.ink,
      error: AppColors.terracotta,
      onError: AppColors.white,
      surface: AppColors.cream,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.stone,
      surfaceContainer: AppColors.sand,
      outline: AppColors.sand,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.cream,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.terracotta,
          foregroundColor: AppColors.white,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
