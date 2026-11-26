import 'package:flutter/material.dart';

/// Centralized color palette for Poseidon Smart Parking.
/// Refined warm-neutral surfaces paired with confident Telkom crimson accents
/// for crisp card hierarchy and generous visual breathing space.
class AppColors {
  AppColors._();

  // Brand & Primary (Telkom University Bandung Crimson)
  static const Color primaryRed = Color(0xFFED1E28);
  static const Color primaryRedDark = Color(0xFFC8141D);
  static const Color avatarDeepRed = Color(0xFFC8141D);
  static const Color primaryRedSoft = Color(0xFFFFF0F1);

  // Backgrounds & Surfaces
  static const Color background = Color(0xFFFFFFFF);
  static const Color pageBackground = Color(0xFFF6F7F9);
  static const Color softRedTint = Color(0xFFFFF2F2);
  static const Color chipBackground = Color(0xFFEEF1F5);
  static const Color surfaceGrey = Color(0xFFF8F9FB);
  static const Color cardSurface = Color(0xFFF3F5F8);
  static const Color lightGrey = Color(0xFFF4F6F8);
  static const Color border = Color(0xFFE6E9EF);
  static const Color subtleCardBorder = Color(0xFFECEFF4);
  static const Color dragHandle = Color(0xFFD5DAE2);

  // Typography
  static const Color textPrimary = Color(0xFF101828);
  static const Color textSecondary = Color(0xFF5F6B7A);
  static const Color textMuted = Color(0xFF98A2B3);

  // Status Indicators
  static const Color statusGreen = Color(0xFF0E9F6E);
  static const Color statusGreenBadgeBg = Color(0xFFECFDF5);
  static const Color statusGreenBadgeText = Color(0xFF047857);

  static const Color statusOrange = Color(0xFFD97706);
  static const Color statusOrangeBadgeBg = Color(0xFFFFFBEB);
  static const Color statusOrangeBadgeText = Color(0xFFB45309);

  static const Color statusRed = Color(0xFFDC2626);
  static const Color statusRedBadgeBg = Color(0xFFFEF2F2);
  static const Color statusGrey = Color(0xFF98A2B3);

  // Map Elements
  static const Color mapBg = Color(0xFFE8ECE9);
  static const Color mapRoad = Color(0xFFFFFFFF);
  static const Color mapRoadSecondary = Color(0xFFE2E6E3);
  static const Color mapWater = Color(0xFFBEE3F8);
  static const Color mapGreenery = Color(0xFFD2E6D5);
}
