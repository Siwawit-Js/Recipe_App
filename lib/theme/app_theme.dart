import 'package:flutter/material.dart';

// ════════════════════════════════════
// COLOR PALETTE
// ════════════════════════════════════
class AppColors {
  AppColors._();

  static const Color bg          = Color(0xFFFFF8F0);
  static const Color brand       = Color(0xFFD95F2B);
  static const Color brandLight  = Color(0xFFFFDDD1);
  static const Color dark        = Color(0xFF1A1A2E);
  static const Color mid         = Color(0xFF7A5C4E);
  static const Color muted       = Color(0xFFC4866A);
  static const Color border      = Color(0xFFFDE4D0);
  static const Color surface     = Color(0xFFFFFFFF);
  static const Color heroPurple  = Color(0xFFC9B8F0);
  static const Color attrBg     = Color(0xFFFFF8F0);
  static const Color shimmer     = Color(0xFFF0E6DC);

  // Card image backgrounds (pastel, one per category)
  static const Color peach    = Color(0xFFFFE4D8);
  static const Color mint     = Color(0xFFD8F5E4);
  static const Color lavender = Color(0xFFEDE7F6);
  static const Color yellow   = Color(0xFFFFF3E0);
  static const Color softPink = Color(0xFFFCE4EC);
  static const Color paleBlue = Color(0xFFE3F2FF);
  static const Color paleLemon = Color(0xFFFFF9C4);

  // Tag pill color pairs (bg / text)
  static const Map<String, List<Color>> tagColors = {
    'orange': [Color(0xFFFFF3E0), Color(0xFFBF360C)],
    'pink':   [Color(0xFFFFE8E4), Color(0xFF9A3412)],
    'green':  [Color(0xFFE8F5E9), Color(0xFF2E7D32)],
    'blue':   [Color(0xFFE3F2FF), Color(0xFF1565C0)],
    'purple': [Color(0xFFEDE7F6), Color(0xFF4527A0)],
    'yellow': [Color(0xFFFFF8E1), Color(0xFF8A6200)],
    'teal':   [Color(0xFFE0F2F1), Color(0xFF00695C)],
  };

  // Macro bar colors
  static const Color proteinBlue = Color(0xFF5B8FF9);
  static const Color carbsAmber  = Color(0xFFF5A623);
  static const Color fatOrange   = Color(0xFFD95F2B);

  /// Returns pastel background color based on recipe category.
  static Color categoryBg(String? category) {
    switch (category) {
      case 'thai':      return peach;
      case 'healthy':   return mint;
      case 'breakfast': return paleLemon;
      case 'dessert':   return softPink;
      case 'drinks':    return paleBlue;
      case 'curry':
      case 'soup':      return lavender;
      case 'rice':
      case 'snack':     return yellow;
      default:          return peach;
    }
  }
}

// ════════════════════════════════════
// SHAPE CONSTANTS
// ════════════════════════════════════
class AppShape {
  AppShape._();

  static const double buttonRadius    = 24.0;
  static const double cardRadius      = 18.0;
  static const double bottomSheetRadius = 28.0;
  static const double attributeIconSize = 30.0;
  static const double inputRadius     = 14.0;
}

// ════════════════════════════════════
// THEME
// ════════════════════════════════════
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bg,
      fontFamily: 'Inter',
      colorScheme: const ColorScheme.light(
        primary: AppColors.brand,
        onPrimary: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.dark,
        outline: AppColors.border,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.dark,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.dark),
        displayMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.dark),
        titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.dark),
        titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.dark),
        bodyMedium: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.mid, height: 1.65),
        labelMedium: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted),
        labelSmall: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AppColors.mid),
      ),
    );
  }
}
