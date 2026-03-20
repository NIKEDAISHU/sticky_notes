import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppThemeId {
  chalkboard,
  fridgeBoard,
  corkboard,
  woodenDesk,
  minimalistTech,
  paperCork,
}

class AppTheme {
  final AppThemeId id;
  final String name;
  final String displayName;
  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;
  final Color surfaceColor;
  final Color textColor;
  final Color accentColor;
  final String fontFamily;
  final String handwritingFont;
  final bool isDark;

  const AppTheme({
    required this.id,
    required this.name,
    required this.displayName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.textColor,
    required this.accentColor,
    required this.fontFamily,
    required this.handwritingFont,
    this.isDark = false,
  });

  ThemeData get themeData {
    final baseTextTheme = GoogleFonts.interTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primaryColor,
        onPrimary: Colors.white,
        secondary: secondaryColor,
        onSecondary: Colors.white,
        tertiary: accentColor,
        onTertiary: Colors.white,
        surface: surfaceColor,
        onSurface: textColor,
        error: const Color(0xFFbe2d06),
        onError: Colors.white,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: GoogleFonts.epilogue(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: textColor,
        ),
        displayMedium: GoogleFonts.epilogue(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
        titleLarge: GoogleFonts.epilogue(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
        bodyLarge: GoogleFonts.beVietnamPro(
          fontSize: 16,
          color: textColor,
        ),
        bodyMedium: GoogleFonts.beVietnamPro(
          fontSize: 14,
          color: textColor,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
      iconTheme: IconThemeData(color: textColor),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}

class AppThemes {
  static const chalkboard = AppTheme(
    id: AppThemeId.chalkboard,
    name: 'chalkboard',
    displayName: 'ChalkBoard',
    primaryColor: Color(0xFFF4D03F),
    secondaryColor: Color(0xFF5D4037),
    backgroundColor: Color(0xFF2D3436),
    surfaceColor: Color(0xFF3E2723),
    textColor: Color(0xFFFFFFFF),
    accentColor: Color(0xFFbe2d06),
    fontFamily: 'Epilogue',
    handwritingFont: 'Gochi Hand',
    isDark: true,
  );

  static const fridgeBoard = AppTheme(
    id: AppThemeId.fridgeBoard,
    name: 'fridgeBoard',
    displayName: 'Fridge Planner',
    primaryColor: Color(0xFF815f00),
    secondaryColor: Color(0xFF815c4e),
    backgroundColor: Color(0xFFe6e2df),
    surfaceColor: Color(0xFFd6d3d1),
    textColor: Color(0xFF393836),
    accentColor: Color(0xFFf95630),
    fontFamily: 'Epilogue',
    handwritingFont: 'Gaegu',
  );

  static const corkboard = AppTheme(
    id: AppThemeId.corkboard,
    name: 'corkboard',
    displayName: 'Corkboard',
    primaryColor: Color(0xFFfec330),
    secondaryColor: Color(0xFFf7c7b7),
    backgroundColor: Color(0xFFd2b48c),
    surfaceColor: Color(0xFFfdf8f6),
    textColor: Color(0xFF393836),
    accentColor: Color(0xFFf7a48b),
    fontFamily: 'Epilogue',
    handwritingFont: 'Patrick Hand',
  );

  static const woodenDesk = AppTheme(
    id: AppThemeId.woodenDesk,
    name: 'woodenDesk',
    displayName: 'Wooden Desk',
    primaryColor: Color(0xFF815f00),
    secondaryColor: Color(0xFF815c4e),
    backgroundColor: Color(0xFF2a1b0a),
    surfaceColor: Color(0xFFfdf8f6),
    textColor: Color(0xFF393836),
    accentColor: Color(0xFFf95630),
    fontFamily: 'Epilogue',
    handwritingFont: 'Reenie Beanie',
    isDark: true,
  );

  static const minimalistTech = AppTheme(
    id: AppThemeId.minimalistTech,
    name: 'minimalistTech',
    displayName: 'Minimalist Tech',
    primaryColor: Color(0xFFfec330),
    secondaryColor: Color(0xFFf7c7b7),
    backgroundColor: Color(0xFF1a1a1a),
    surfaceColor: Color(0xFF2a2a2a),
    textColor: Color(0xFFfffbff),
    accentColor: Color(0xFFf7a48b),
    fontFamily: 'Epilogue',
    handwritingFont: 'Courier Prime',
    isDark: true,
  );

  static const paperCork = AppTheme(
    id: AppThemeId.paperCork,
    name: 'paperCork',
    displayName: 'Paper Cork',
    primaryColor: Color(0xFFfec330),
    secondaryColor: Color(0xFFf7c7b7),
    backgroundColor: Color(0xFFfdf8f6),
    surfaceColor: Color(0xFFfffbff),
    textColor: Color(0xFF393836),
    accentColor: Color(0xFFf7a48b),
    fontFamily: 'Epilogue',
    handwritingFont: 'Indie Flower',
  );

  static AppTheme getTheme(String name) {
    switch (name) {
      case 'chalkboard':
        return chalkboard;
      case 'fridgeBoard':
        return fridgeBoard;
      case 'corkboard':
        return corkboard;
      case 'woodenDesk':
        return woodenDesk;
      case 'minimalistTech':
        return minimalistTech;
      case 'paperCork':
        return paperCork;
      default:
        return corkboard;
    }
  }

  static List<AppTheme> get allThemes => [
        chalkboard,
        fridgeBoard,
        corkboard,
        woodenDesk,
        minimalistTech,
        paperCork,
      ];
}
