import 'package:flutter/material.dart';

/// PrivacyGuard AI — Light Glassmorphism Palette
/// Sky Blue × Royal Blue × Lemon Yellow
class AppColors {
  AppColors._();

  // Brand Accents
  static const Color electricLavender = Color(0xFF1D4ED8); // Royal Blue (primary)
  static const Color lightLavender = Color(0xFF0EA5E9);    // Sky Blue (secondary accent)
  static const Color deepLavender = Color(0xFF1E40AF);     // Deep Royal Blue
  static const Color lemonYellow = Color(0xFFFACC15);      // Lemon Yellow highlight
  static const Color lemonSoft = Color(0xFFFEF08A);        // Soft Lemon tint
  static const Color pinkAccent = Color(0xFFFACC15);       // Highlight dot (Lemon Yellow)
  static const Color lavenderGlow = Color(0xFF38BDF8);     // Sky Blue glow

  // Light Sky-Blue Surfaces
  static const Color primaryBg = Color(0xFFF0F9FF);        // Sky Mist Background
  static const Color secondaryBg = Color(0xFFE0F2FE);      // Soft Sky Blue
  static const Color cardBg = Color(0xFFFFFFFF);           // Frosted White Base
  static const Color elevatedCard = Color(0xFFF8FAFC);

  // Dark Navy & Slate Text on Light Surfaces
  static const Color primaryText = Color(0xFF0F172A);      // Deep Navy Text
  static const Color metallicSilver = Color(0xFF334155);   // Slate 700
  static const Color lightSilver = Color(0xFF1E293B);      // Slate 800
  static const Color mutedSilver = Color(0xFF475569);      // Slate 600
  static const Color border = Color(0xFFBAE6FD);           // Sky 200 Border
  static const Color borderVariant = Color(0xFF93C5FD);    // Royal-Sky Border

  // Semantic Status
  static const Color success = Color(0xFF16A34A);          // Emerald Green
  static const Color warning = Color(0xFFEAB308);          // Warm Lemon/Amber
  static const Color error = Color(0xFFDC2626);            // Crisp Red

  // Gradients
  static const LinearGradient lavenderGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF0EA5E9)],        // Royal Blue -> Sky Blue
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient silverMetallicGradient = LinearGradient(
    colors: [Color(0xFFFEF08A), Color(0xFFFACC15)],        // Soft Lemon -> Lemon Yellow
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkSurfaceGradient = LinearGradient(
    colors: [Color(0xCCFFFFFF), Color(0x99E0F2FE)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
