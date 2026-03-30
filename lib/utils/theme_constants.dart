import 'package:flutter/material.dart';

class ThemeConstants {
  // Private constructor to prevent instantiation
  ThemeConstants._();

  // Primary colors - Dark theme base
  static const Color background = Color(0xFF0F1419);
  static const Color cardBackground = Color(0xFF1A1F2E);
  static const Color toolbarBackground = Color(0xFF151A28);
  static const Color editorBackground = Color(0xFF1E1E1E);
  static const Color lineNumberBackground = Color(0xFF252526);
  
  // Accent colors
  static const Color primaryColor = Color(0xFF6366F1); // Indigo
  static const Color secondaryColor = Color(0xFF8B5CF6); // Purple
  static const Color accentColor = Color(0xFF06B6D4); // Cyan
  
  // Status colors
  static const Color successColor = Color(0xFF10B981); // Emerald
  static const Color warningColor = Color(0xFFF59E0B); // Amber
  static const Color errorColor = Color(0xFFEF4444); // Red
  static const Color infoColor = Color(0xFF3B82F6); // Blue
  
  // Text colors
  static const Color textColor = Color(0xFFF1F5F9);
  static const Color textMuted = Color(0xFF94A3B8);
  
  // Border colors
  static const Color borderColor = Color(0xFF2D3748);
  
  // Syntax highlighting colors (for future use)
  static const Color keywordColor = Color(0xFFC678DD); // Purple
  static const Color typeColor = Color(0xFFE5C07B); // Yellow
  static const Color stringColor = Color(0xFF98C379); // Green
  static const Color functionColor = Color(0xFF61AFEF); // Blue
  static const Color commentColor = Color(0xFF5C6370); // Gray
  static const Color numberColor = Color(0xFFD19A66); // Orange
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryColor, secondaryColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    colors: [cardBackground, Color(0xFF1E2538)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  // Shadows
  static List<BoxShadow> get elevation1 => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.1),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> get elevation2 => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.15),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> get glow => [
    BoxShadow(
      color: primaryColor.withValues(alpha: 0.3),
      blurRadius: 12,
      spreadRadius: 2,
    ),
  ];
  
  // Border radius
  static const BorderRadius smallRadius = BorderRadius.all(Radius.circular(4));
  static const BorderRadius mediumRadius = BorderRadius.all(Radius.circular(8));
  static const BorderRadius largeRadius = BorderRadius.all(Radius.circular(12));
  static const BorderRadius xlargeRadius = BorderRadius.all(Radius.circular(16));
  
  // Animation durations
  static const Duration fastAnimation = Duration(milliseconds: 150);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);
  
  // Spacing
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
}

// App theme configuration
class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ThemeConstants.background,
      primaryColor: ThemeConstants.primaryColor,
      colorScheme: const ColorScheme.dark(
        primary: ThemeConstants.primaryColor,
        secondary: ThemeConstants.secondaryColor,
        surface: ThemeConstants.cardBackground,
        error: ThemeConstants.errorColor,
      ),
      
      // Card theme
      cardTheme: CardThemeData(
        color: ThemeConstants.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: ThemeConstants.borderColor),
        ),
      ),
      
      // AppBar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: ThemeConstants.toolbarBackground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: ThemeConstants.textColor,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      
      // Button themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ThemeConstants.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ThemeConstants.textColor,
          side: const BorderSide(color: ThemeConstants.borderColor),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: ThemeConstants.textColor,
        ),
      ),
      
      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ThemeConstants.background,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: ThemeConstants.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: ThemeConstants.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: ThemeConstants.primaryColor),
        ),
        hintStyle: TextStyle(
          color: ThemeConstants.textColor.withValues(alpha: 0.3),
        ),
      ),
      
      // Slider theme
      sliderTheme: SliderThemeData(
        activeTrackColor: ThemeConstants.primaryColor,
        inactiveTrackColor: ThemeConstants.borderColor,
        thumbColor: ThemeConstants.primaryColor,
        overlayColor: ThemeConstants.primaryColor.withValues(alpha: 0.2),
      ),
      
      // Text themes
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: ThemeConstants.textColor,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: ThemeConstants.textColor,
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: ThemeConstants.textColor,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: ThemeConstants.textColor,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: ThemeConstants.textColor,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: ThemeConstants.textColor,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: ThemeConstants.textColor,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: ThemeConstants.textColor,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: ThemeConstants.textMuted,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: ThemeConstants.textColor,
        ),
      ),
      
      // Divider theme
      dividerTheme: const DividerThemeData(
        color: ThemeConstants.borderColor,
        thickness: 1,
        space: 1,
      ),
      
      // SnackBar theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ThemeConstants.cardBackground,
        contentTextStyle: const TextStyle(color: ThemeConstants.textColor),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      
      // Bottom sheet theme
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: ThemeConstants.cardBackground,
        modalBackgroundColor: ThemeConstants.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }
}
