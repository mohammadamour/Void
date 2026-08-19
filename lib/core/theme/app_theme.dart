import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class VoidTheme {
  static const Color black = Color(0xFF000000);
  static const Color grey800 = Color(0xFF1A1A1A);
  static const Color grey900 = Color(0xFF0A0A0A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color accentRed = Color(0xFFFF0000);
  
  // Premium "Void" Palette
  static const Color critical = Color(0xFF8B0000);   // Deep Crimson/Oxblood
  static const Color important = Color(0xFFC29B00);  // Muted Amber/Gold
  static const Color defaultSlate = Color(0xFF2F2F2F); // Slate Grey
  static const Color completed = Color(0xFF1B5E20);    // Deep Forest Green

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: black,
    colorScheme: const ColorScheme.dark(
      surface: black,
      onSurface: white,
      primary: white,
      onPrimary: black,
      secondary: Colors.grey,
      onSecondary: white,
      error: accentRed,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: black,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: white,
        fontSize: 14,
        fontWeight: FontWeight.bold,
        letterSpacing: 4,
      ),
      iconTheme: IconThemeData(color: white),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: white, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(color: white),
      bodyMedium: TextStyle(color: Colors.white70),
    ),
  );

  static void setSystemUIOverlay() {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: black,
      systemNavigationBarIconBrightness: Brightness.light,
    ));
  }
}
