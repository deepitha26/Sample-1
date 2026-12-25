import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Warm, calm, low-glare toddler palette
  static const Color creamBg = Color(0xFFFFF8EE);
  static const Color warmCard = Color(0xFFFFFFFF);
  static const Color tealPrimary = Color(0xFF237A78);
  static const Color tealSoft = Color(0xFFD6F0EE);
  static const Color coralAccent = Color(0xFFD9644A);
  static const Color coralSoft = Color(0xFFFDE5DE);
  static const Color amberAccent = Color(0xFFE09F24);
  static const Color amberSoft = Color(0xFFFFF1CF);
  static const Color lavenderAccent = Color(0xFF6B5E99);
  static const Color lavenderSoft = Color(0xFFECE8F7);
  static const Color skyAccent = Color(0xFF3282A8);
  static const Color skySoft = Color(0xFFDCF0FA);
  static const Color inkDark = Color(0xFF253238);
  static const Color inkMuted = Color(0xFF5A6B73);

  // Dark theme palette (low-contrast gentle evening colors)
  static const Color nightBg = Color(0xFF1A2229);
  static const Color nightCard = Color(0xFF25303A);
  static const Color nightTeal = Color(0xFF62C3BF);
  static const Color nightText = Color(0xFFF2ECE1);
}

class AppTheme {
  AppTheme._();

  static const String tamilFontFamily = 'NotoSansTamil';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.tealPrimary,
      brightness: Brightness.light,
      surface: AppColors.creamBg,
      primary: AppColors.tealPrimary,
      secondary: AppColors.coralAccent,
      tertiary: AppColors.lavenderAccent,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.creamBg,
      fontFamily: tamilFontFamily,
      fontFamilyFallback: const ['Roboto', 'sans-serif'],
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.creamBg,
        foregroundColor: AppColors.inkDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: tamilFontFamily,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.inkDark,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.warmCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: AppColors.tealPrimary.withValues(alpha: 0.12)),
        ),
      ),
      textTheme: _buildTextTheme(AppColors.inkDark, AppColors.inkMuted),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: const TextStyle(
            fontFamily: tamilFontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: const TextStyle(
            fontFamily: tamilFontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 8,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
        activeTrackColor: AppColors.tealPrimary,
        inactiveTrackColor: AppColors.tealSoft,
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.nightTeal,
      brightness: Brightness.dark,
      surface: AppColors.nightBg,
      primary: AppColors.nightTeal,
      secondary: const Color(0xFFF0937A),
      tertiary: const Color(0xFFB3A6DB),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.nightBg,
      fontFamily: tamilFontFamily,
      fontFamilyFallback: const ['Roboto', 'sans-serif'],
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.nightBg,
        foregroundColor: AppColors.nightText,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: tamilFontFamily,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.nightText,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.nightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: AppColors.nightTeal.withValues(alpha: 0.22)),
        ),
      ),
      textTheme: _buildTextTheme(AppColors.nightText, const Color(0xFFB8C7CE)),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: const TextStyle(
            fontFamily: tamilFontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: const TextStyle(
            fontFamily: tamilFontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      headlineLarge: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: primary, height: 1.25),
      headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: primary, height: 1.3),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: primary, height: 1.35),
      titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: primary, height: 1.35),
      bodyLarge: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: primary, height: 1.45),
      bodyMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: secondary, height: 1.45),
      labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: primary),
    );
  }
}
