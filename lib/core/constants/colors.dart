import 'package:flutter/material.dart';

/// Deileife App Colors
/// Based on Saudi Arabian Flag Colors
/// Primary: Saudi Green, Secondary: Gold/Red accents
class AppColors {
  AppColors._();

  // Primary Colors - Saudi Green
  static const Color primary = Color(0xFF006C35); // Saudi Green
  static const Color primaryLight = Color(0xFF00A651);
  static const Color primaryDark = Color(0xFF004D25);

  // Secondary Colors - Gold/Red accents
  static const Color secondary = Color(0xFFD4AF37); // Gold
  static const Color secondaryLight = Color(0xFFE5C158);
  static const Color secondaryDark = Color(0xFFC49A1A);

  // Accent Red (for important actions)
  static const Color accent = Color(0xFFC62828);
  static const Color accentLight = Color(0xFFEF5350);

  // Background Colors
  static const Color background = Color(0xFFFFFFFF);
  static const Color backgroundGrey = Color(0xFFF5F5F5);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textLight = Color(0xFFBDBDBD);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Status Colors
  static const Color success = Color(0xFF00A651); // Saudi Green
  static const Color error = Color(0xFFC62828); // Red
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // Order Status Colors
  static const Color pending = Color(0xFFFF9800); // Orange - waiting
  static const Color accepted = Color(0xFF2196F3); // Blue - accepted
  static const Color preparing = Color(0xFF9C27B0); // Purple - preparing
  static const Color ready = Color(0xFF00A651); // Green - ready
  static const Color pickedUp = Color(0xFF3F51B5); // Indigo - picked up
  static const Color delivering = Color(0xFF00BCD4); // Cyan - delivering
  static const Color delivered = Color(0xFF00A651); // Green - completed
  static const Color cancelled = Color(0xFFC62828); // Red - cancelled

  // Divider & Border
  static const Color divider = Color(0xFFE0E0E0);
  static const Color border = Color(0xFFBDBDBD);

  // Shadow
  static const Color shadow = Color(0x1A000000);
}
