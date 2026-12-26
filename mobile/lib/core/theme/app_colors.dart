import 'package:flutter/material.dart';

/// PrivacyGuard AI — Award-Winning Cybersecurity & AI Analytics Palette
/// Deep Black (#090B10) × Dark Charcoal (#12151D) × Electric Emerald (#00E5A8) × Neon Lime (#D5FF63) × Electric Purple (#A78BFA)
class AppColors {
  AppColors._();

  // Core Futuristic Cybersecurity Palette
  static const Color deepBlack = Color(0xFF090B10);
  static const Color darkCharcoal = Color(0xFF12151D);
  static const Color surfaceElevated = Color(0xFF181C27);
  static const Color electricEmerald = Color(0xFF00E5A8);
  static const Color neonLime = Color(0xFFD5FF63);
  static const Color electricPurple = Color(0xFFA78BFA);
  static const Color softLavender = Color(0xFFC4B5FD);

  // Brand Accents (aliased for seamless compatibility across all modules)
  static const Color electricLavender = electricPurple;
  static const Color lightLavender = electricEmerald;
  static const Color deepLavender = Color(0xFF7C3AED);
  static const Color lemonYellow = neonLime;
  static const Color lemonSoft = Color(0xFFE9FF9E);
  static const Color pinkAccent = neonLime;
  static const Color lavenderGlow = electricEmerald;

  // Surfaces
  static const Color primaryBg = deepBlack;
  static const Color secondaryBg = darkCharcoal;
  static const Color cardBg = darkCharcoal;
  static const Color elevatedCard = surfaceElevated;

  // Typography
  static const Color primaryText = Color(0xFFF8FAFC);
  static const Color metallicSilver = Color(0xFFCBD5E1);
  static const Color lightSilver = Color(0xFFE2E8F0);
  static const Color mutedSilver = Color(0xFF94A3B8);
  static const Color border = Color(0x26FFFFFF); // subtle transparent white
  static const Color borderVariant = Color(0x4D00E5A8); // emerald glass border

  // Semantic Status
  static const Color success = electricEmerald;
  static const Color warning = neonLime;
  static const Color error = Color(0xFFFF5A79);

  // Gradients
  static const LinearGradient lavenderGradient = LinearGradient(
    colors: [electricEmerald, electricPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emeraldLimeGradient = LinearGradient(
    colors: [electricEmerald, neonLime],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient silverMetallicGradient = LinearGradient(
    colors: [softLavender, electricPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkSurfaceGradient = LinearGradient(
    colors: [Color(0xE612151D), Color(0xCC090B10)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Light Theme Alternative Palette
  static const Color lightBg = Color(0xFFF4F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightMutedText = Color(0xFF475569);
  static const Color lightBorder = Color(0xFFE2E8F0);
}
