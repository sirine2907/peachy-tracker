import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Soft & cute palette: peach accent, cream background, plum dark cards.
class Peach {
  static const accent = Color(0xFFFF7A50);
  static const soft = Color(0xFFFFE6DC);
  static const plum = Color(0xFF2B2230);
  static const green = Color(0xFF34B27D);
  static const protein = Color(0xFFFF7A50);
  static const carbs = Color(0xFFF4B740);
  static const fat = Color(0xFF8B8FF0);
  static const creamBg = Color(0xFFFFF7F2);
  static const darkBg = Color(0xFF17131A);
  static const darkCard = Color(0xFF241D27);
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: Peach.accent,
    brightness: brightness,
  ).copyWith(
    primary: Peach.accent,
    onPrimary: Colors.white,
    surface: dark ? Peach.darkCard : Colors.white,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? Peach.darkBg : Peach.creamBg,
  );
  return base.copyWith(textTheme: GoogleFonts.nunitoTextTheme(base.textTheme));
}

extension ThemeX on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get muted => Theme.of(this).colorScheme.onSurface.withValues(alpha: 0.55);
  Color get track => isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFF5ECE7);
}
