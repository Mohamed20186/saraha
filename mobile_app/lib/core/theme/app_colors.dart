import 'package:flutter/material.dart';

/// Colors copied from the web frontend (frontend/tailwind.config.js and
/// src/index.css) so both apps look the same.
class AppColors {
  AppColors._();

  // brand (violet) scale
  static const brand50 = Color(0xFFF5F3FF);
  static const brand100 = Color(0xFFEDE9FE);
  static const brand200 = Color(0xFFDDD6FE);
  static const brand300 = Color(0xFFC4B5FD);
  static const brand400 = Color(0xFFA78BFA);
  static const brand500 = Color(0xFF8B5CF6);
  static const brand600 = Color(0xFF7C3AED);
  static const brand700 = Color(0xFF6D28D9);
  static const brand900 = Color(0xFF2E1065);

  static const fuchsia500 = Color(0xFFD946EF);
  static const fuchsia600 = Color(0xFFC026D3);
  static const pink500 = Color(0xFFEC4899);

  // slate (neutrals)
  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate600 = Color(0xFF475569);
  static const slate700 = Color(0xFF334155);
  static const slate800 = Color(0xFF1E293B);
  static const slate900 = Color(0xFF0F172A);
  static const slate950 = Color(0xFF020617);

  static const rose500 = Color(0xFFF43F5E);
  static const red600 = Color(0xFFDC2626);
  static const emerald50 = Color(0xFFECFDF5);
  static const emerald700 = Color(0xFF047857);
  static const amber400 = Color(0xFFFBBF24);

  /// `bg-gradient-to-r from-brand-600 via-fuchsia-600 to-brand-600`
  static const buttonGradient = LinearGradient(
    colors: [brand600, fuchsia600, brand600],
  );

  /// `bg-gradient-to-br from-brand-600 to-fuchsia-600` (logo, avatars)
  static const markGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brand600, fuchsia600],
  );

  /// Share-link card: `from-brand-600 via-fuchsia-600 to-pink-500`
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brand600, fuchsia600, pink500],
  );

  /// Top accent bar of the auth card.
  static const accentGradient = LinearGradient(
    colors: [brand500, fuchsia500, pink500],
  );
}
