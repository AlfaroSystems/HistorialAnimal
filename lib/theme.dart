import 'package:flutter/material.dart';

// Paleta de colores personalizada con #0000FF como color primario
const MaterialColor customBlue = MaterialColor(
  0xFF0000FF,
  <int, Color>{
    50: Color(0xFFECECFF),
    100: Color(0xFFD9D9FF),
    200: Color(0xFFB3B3FF),
    300: Color(0xFF8C8CFF),
    400: Color(0xFF6666FF),
    500: Color(0xFF0000FF), // #0000FF principal
    600: Color(0xFF0000E6),
    700: Color(0xFF0000CC),
    800: Color(0xFF0000B3),
    900: Color(0xFF000099),
  },
);

ThemeData getAppTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: customBlue,
      primary: customBlue,
      secondary: Colors.amberAccent,
    ),
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: customBlue,
      foregroundColor: Colors.white,
      elevation: 2,
    ),
    cardTheme: CardThemeData(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: customBlue,
      foregroundColor: Colors.white,
    ),
  );
}
