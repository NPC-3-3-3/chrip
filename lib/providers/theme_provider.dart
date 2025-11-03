// lib/providers/theme_provider.dart
import 'package:flutter/material.dart';

// A custom dark theme using a teal primary color.
final _darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: Colors.teal,
  colorScheme: const ColorScheme.dark(
    primary: Colors.teal,
    secondary: Colors.tealAccent,
    background: Color(0xFF121212), // Explicitly define background
    surface: Color(0xFF1F1F1F),   // Explicitly define surface (cards, etc.)
  ),
  scaffoldBackgroundColor: const Color(0xFF121212), // Standard dark background
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF1F1F1F),
    elevation: 0,
  ),
  cardColor: const Color(0xFF1F1F1F),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: Colors.teal,
    foregroundColor: Colors.white,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.teal,
      foregroundColor: Colors.white,
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: Colors.teal),
  ),
);

// A standard light theme.
final _lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: Colors.teal,
  colorScheme: const ColorScheme.light(
    primary: Colors.teal,
    secondary: Colors.teal,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.teal,
    foregroundColor: Colors.white,
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: Colors.teal,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.teal,
      foregroundColor: Colors.white,
    ),
  ),
);


// --- THIS IS THE CORRECTED CLASS ---
class ThemeProvider extends ChangeNotifier {
  // We now store the ThemeMode instead of the full ThemeData object.
  // This is the modern, standard way to handle themes.
  ThemeMode _themeMode = ThemeMode.dark; // Default to dark mode.

  /// This is the public getter that main.dart needs.
  /// It exposes the current theme mode (light, dark, or system).
  /// THIS LINE FIXES THE COMPILE ERROR.
  ThemeMode get themeMode => _themeMode;

  /// A public getter to access your custom light theme data.
  ThemeData get lightTheme => _lightTheme;

  /// A public getter to access your custom dark theme data.
  ThemeData get darkTheme => _darkTheme;

  /// A convenience getter that other widgets can use to quickly
  /// check if the app is currently in dark mode.
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// The function to toggle the theme state. It's called from the settings screen.
  /// It takes a boolean to decide whether to switch to dark mode or light mode.
  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    // This is crucial: it notifies all listening widgets (like MaterialApp) to rebuild.
    notifyListeners();
  }
}
