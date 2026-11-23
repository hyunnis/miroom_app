import 'package:flutter/material.dart';

class MiColors {
  static const background = Color(0xFFF7EFFD);
  static const surface = Colors.white;
  static const lavender = Color(0xFFA276DE);
  static const lavenderSoft = Color(0xFFE9DCF8);
  static const lavenderPale = Color(0xFFF3EBFC);
  static const plum = Color(0xFF481C26);
  static const ink = Color(0xFF29232E);
  static const muted = Color(0xFF827889);
  static const border = Color(0xFFE4D8EC);
}

ThemeData miRoomTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: MiColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: MiColors.lavender,
      primary: MiColors.lavender,
      secondary: MiColors.plum,
      surface: Colors.white,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: MiColors.plum),
      titleLarge: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: MiColors.ink),
      titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: MiColors.ink),
      bodyMedium: TextStyle(fontSize: 14, height: 1.4, color: MiColors.ink),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: MiColors.background,
      foregroundColor: MiColors.ink,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: TextStyle(color: MiColors.ink, fontWeight: FontWeight.w800, fontSize: 19),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: MiColors.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: MiColors.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: MiColors.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: MiColors.lavender, width: 2)),
    ),
  );
}
