import 'package:flutter/material.dart';

class AppColors {
  static const Color teal = Color(0xFF0F4C5C);
  static const Color tealHover = Color(0xFF176174);
  static const Color amber = Color(0xFFF4A261);
  static const Color paper = Color(0xFFF7F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF1A202C);
  static const Color muted = Color(0xFF56677D);
  static const Color mint = Color(0xFFE8F3EF);
  static const Color line = Color(0xFFDFE8E8);
  static const Color segmentedTrack = Color(0xFFEAF0F0);
  static const Color inactiveDot = Color(0xFFAABDC1);
  static const Color switchTrackOff = Color(0xFF687C87);
  static const Color dragHandle = Color(0xFFBAC9CA);
  static const Color ringTrack = Color(0xFFE4EFEC);
  static const Color splashSubtitle = Color(0xFFE3F1ED);

  static const Color goodBg = Color(0xFFDDF5EA);
  static const Color goodText = Color(0xFF155B47);
  static const Color goodRing = Color(0xFF10B981);

  static const Color moderateBg = Color(0xFFFFF0D9);
  static const Color moderateText = Color(0xFF79460A);
  static const Color moderateRing = Color(0xFFF59E0B);

  static const Color avoidBg = Color(0xFFFDE6E5);
  static const Color avoidText = Color(0xFF922D2B);
  static const Color avoidRing = Color(0xFFEF4444);

  static const Color chartGrid = Color(0xFFE2EAE9);
  static const Color chartRain = Color(0xFFB6DCD5);

  static const Color mapCanvas = Color(0xFFE7F0F0);
  static const Color mapGrid = Color(0xFFCEDFDF);
  static const Color mapLand = Color(0xFFF8F6E9);
  static const Color mapStroke = Color(0xFF9EBBB2);
  static const Color mapDash = Color(0xFFC5D7CB);
  static const Color mapLabel = Color(0xFF647465);
}

class AppRadii {
  static const double card = 16;
  static const double control = 12;
  static const double hero = 24;
  static const double pill = 999;
}

class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x10163B42),
      blurRadius: 10,
      offset: Offset(0, 3),
    ),
  ];
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.teal,
        primary: AppColors.teal,
        secondary: AppColors.amber,
        surface: AppColors.surface,
        onPrimary: Colors.white,
        onSecondary: AppColors.ink,
        onSurface: AppColors.ink,
      ),
      scaffoldBackgroundColor: AppColors.paper,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displaySmall: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        headlineSmall: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
          letterSpacing: -0.4,
          height: 1.2,
        ),
        titleLarge: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
          letterSpacing: -0.3,
        ),
        titleMedium: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
          letterSpacing: -0.2,
        ),
        titleSmall: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        bodyLarge: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.ink,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.muted,
          height: 1.4,
        ),
        labelLarge: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        labelSmall: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.muted,
          letterSpacing: 0.2,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: const TextStyle(
          color: AppColors.muted,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          borderSide: const BorderSide(color: AppColors.teal, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          borderSide: const BorderSide(color: AppColors.avoidRing),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
          borderSide: const BorderSide(color: AppColors.avoidRing, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.control),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.teal,
          backgroundColor: AppColors.surface,
          minimumSize: const Size(0, 48),
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.control),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
