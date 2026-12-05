import 'package:flutter/material.dart';

class NeoPalette {
  const NeoPalette({
    required this.canvas,
    required this.subtleStrip,
    required this.card,
    required this.inputFill,
    required this.muted,
    required this.divider,
    required this.border,
    required this.shadow,
    required this.textPrimary,
    required this.textSecondary,
    required this.teal,
    required this.mintSoft,
    required this.mintBanner,
    required this.mint,
    required this.lavender,
    required this.lavenderSoft,
    required this.pink,
    required this.pinkSoft,
    required this.yellow,
    required this.yellowSoft,
    required this.sheetBg,
    required this.navBarBg,
    required this.navBarInactiveIcon,
    required this.navBarBorder,
    required this.isDark,
  }) : purple = lavender,
       coral = pink,
       cyan = teal;

  final Color canvas;
  final Color subtleStrip;
  final Color card;
  final Color inputFill;
  final Color muted;
  final Color divider;
  final Color border;
  final Color shadow;
  final Color textPrimary;
  final Color textSecondary;
  final Color teal;
  final Color mintSoft;
  final Color mintBanner;
  final Color mint;
  final Color lavender;
  final Color lavenderSoft;
  final Color pink;
  final Color pinkSoft;
  final Color yellow;
  final Color yellowSoft;
  final Color sheetBg;
  final Color navBarBg;
  final Color navBarInactiveIcon;
  final Color navBarBorder;
  final bool isDark;

  final Color purple;
  final Color coral;
  final Color cyan;

  Color foregroundFor(Color background) {
    if (background == card) return textPrimary;
    return ThemeData.estimateBrightnessForColor(background) == Brightness.dark
        ? textPrimary
        : Colors.black;
  }

  static const NeoPalette light = NeoPalette(
    canvas: Color(0xFFFFFFFF),
    subtleStrip: Color(0xFFF8F7FC),
    card: Color(0xFFFFFFFF),
    inputFill: Color(0xFFFFFFFF),
    muted: Color(0xFFF4F3F8),
    divider: Color(0xFFE6E4EE),
    border: Color(0xFF1C1B22),
    shadow: Color(0xFF1C1B22),
    textPrimary: Color(0xFF1C1B22),
    textSecondary: Color(0xFF6F6D7B),
    teal: Color(0xFF5EC2BA),
    mintSoft: Color(0xFFE5F7F5),
    mintBanner: Color(0xFFB4EAE5),
    mint: Color(0xFF6EE7B7),
    lavender: Color(0xFFD7B9F7),
    lavenderSoft: Color(0xFFF2E8FE),
    pink: Color(0xFFF9B9B7),
    pinkSoft: Color(0xFFFEECEB),
    yellow: Color(0xFFFDE68A),
    yellowSoft: Color(0xFFFEF7D6),
    sheetBg: Color(0xFF5EC2BA),
    navBarBg: Color(0xFF5EC2BA),
    navBarInactiveIcon: Color(0xFFFFFFFF),
    navBarBorder: Color(0xFF1C1B22),
    isDark: false,
  );

  static const NeoPalette dark = NeoPalette(
    canvas: Color(0xFF14131A),
    subtleStrip: Color(0xFF1A1923),
    card: Color(0xFF201F2B),
    inputFill: Color(0xFF171620),
    muted: Color(0xFF2B2A38),
    divider: Color(0xFF323042),
    border: Color(0xFF46445C),
    shadow: Color(0xFF07060B),
    textPrimary: Color(0xFFF4F3FA),
    textSecondary: Color(0xFFA4A2B5),
    teal: Color(0xFF4DB8B0),
    mintSoft: Color(0xFF1A3132),
    mintBanner: Color(0xFF204244),
    mint: Color(0xFF5CD6A4),
    lavender: Color(0xFFC6A4F2),
    lavenderSoft: Color(0xFF2A223B),
    pink: Color(0xFFEFA3A1),
    pinkSoft: Color(0xFF392227),
    yellow: Color(0xFFF2D675),
    yellowSoft: Color(0xFF352F1D),
    sheetBg: Color(0xFF1E3538),
    navBarBg: Color(0xFF1F373A),
    navBarInactiveIcon: Color(0xFFB7DCD9),
    navBarBorder: Color(0xFF46666A),
    isDark: true,
  );

  static NeoPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
