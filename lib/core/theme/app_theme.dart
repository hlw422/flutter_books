import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFFFB0101);
  static const Color lightBackground = Colors.white;
  static const Color darkBackground = Colors.black;
  static const Color lightSurface = Color(0xFFF2F2F2);
  static const Color darkSurface = Color(0xFF141414);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        onPrimary: Colors.white,
        secondary: primaryColor,
        tertiary: Colors.black,
        surface: lightSurface,
      ),
      textTheme: _buildTextTheme(Brightness.light),
      fontFamily: GoogleFonts.nunito().fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBackground,
        elevation: 0,
      ),
      scaffoldBackgroundColor: lightBackground,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: primaryColor,
        onPrimary: Colors.black,
        secondary: primaryColor,
        tertiary: Colors.white,
        surface: darkSurface,
      ),
      textTheme: _buildTextTheme(Brightness.dark),
      fontFamily: GoogleFonts.nunito().fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0,
      ),
      scaffoldBackgroundColor: darkBackground,
    );
  }

  static TextTheme _buildTextTheme(Brightness brightness) {
    final textColor =
        brightness == Brightness.light ? Colors.black : Colors.white;
    final secondaryColor = brightness == Brightness.light
        ? const Color(0xFF595E60)
        : const Color(0xFFF5F5F5);

    return TextTheme(
      displayLarge: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 21,
      ),
      displayMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
      headlineMedium: TextStyle(color: secondaryColor),
      headlineSmall: TextStyle(
        color: brightness == Brightness.light
            ? const Color(0xFF7F7F7F)
            : const Color(0xFFE8E2E2),
      ),
    );
  }
}
