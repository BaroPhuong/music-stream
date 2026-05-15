import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary     = Color(0xFF1DB954);
  static const Color primaryDark = Color(0xFF158A3D);

  static const Color darkBg      = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkCard    = Color(0xFF282828);

  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3B3B3);
  static const Color textHint      = Color(0xFF535353);

  static const Color error   = Color(0xFFE53935);
  static const Color success = Color(0xFF1DB954);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1DB954), Color(0xFF158A3D)],
  );

  static const LinearGradient homeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A3A2A), Color(0xFF121212)],
  );

  static const LinearGradient playerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A3A2A), Color(0xFF0D1F15), Color(0xFF121212)],
  );
}