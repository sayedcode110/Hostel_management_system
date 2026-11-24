import 'package:flutter/material.dart';

class AppTheme {
  static const navy = Color(0xFF172B4D);
  static const blue = Color(0xFF315EFB);
  static const background = Color(0xFFF5F7FB);
  static const muted = Color(0xFF77839A);
  static const border = Color(0xFFE8ECF3);
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue, surface: Colors.white),
    fontFamily: 'Arial',
    appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: navy, elevation: 0, centerTitle: false),
    cardTheme: CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: border))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: const Color(0xFFF8FAFD), contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      hintStyle: const TextStyle(color: muted, fontSize: 13),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: blue, width: 1.4)),
    ),
  );
}
