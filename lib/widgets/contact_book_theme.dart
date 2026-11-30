import 'package:flutter/material.dart';

const contactPurple = Color(0xFF5B3DF5);
const contactBackground = Color(0xFFF6F4FF);
const contactInk = Color(0xFF1C1633);
const contactMuted = Color(0xFF575072);
const contactYellow = Color(0xFFFFD166);
const contactYellowInk = Color(0xFF2B1D00);
const contactMint = Color(0xFF7CE0C3);
const contactMintInk = Color(0xFF062E25);
const contactPink = Color(0xFFFFB0BC);
const contactPinkInk = Color(0xFF47000F);
const contactRed = Color(0xFFC2294A);

ThemeData contactBookTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: contactPurple).copyWith(
    primary: contactPurple,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: contactInk,
    onSurfaceVariant: contactMuted,
    error: contactRed,
  );
  final theme = ThemeData(colorScheme: scheme, useMaterial3: true);
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: const BorderSide(color: Color(0xFFDDD7FF), width: 2),
  );

  return theme.copyWith(
    scaffoldBackgroundColor: contactBackground,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: const BorderSide(color: contactPurple, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 54),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
    ),
  );
}
