import 'package:flutter/material.dart';

/// PrivacyGuard AI — Apple-Inspired Liquid Glass Design System
/// Pure White, Soft White, Silver, Graphite, Deep Charcoal, Mist Grey,
/// Soft Blue, Muted Lavender & Restrained Sage Green (No Neon / No Cyberpunk)
class AppColors {
  AppColors._();

  // Primary Apple Liquid Glass Palette
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color softWhite = Color(0xFFF7F8FA);
  static const Color silver = Color(0xFFE6E8EC);
  static const Color graphite = Color(0xFF343840);
  static const Color deepCharcoal = Color(0xFF17191E);
  static const Color mistGrey = Color(0xFFADB3BD);
  static const Color softBlue = Color(0xFFDCEBFA);
  static const Color mutedLavender = Color(0xFFEAE4F6);

  // Restrained Semantic Colors
  static const Color privacyGreen = Color(0xFF4B9E82); // muted sage/emerald pill (matches reference)
  static const Color privacyAmber = Color(0xFFC28E4C);
  static const Color privacyRed = Color(0xFFC45B5B);
  static const Color accentBlue = Color(0xFF4A78B8);

  // Backward-compatible aliases (all refined — zero neon)
  static const Color deepBlack = deepCharcoal;
  static const Color darkCharcoal = Color(0xFF22252C);
  static const Color surfaceElevated = Color(0xFF2B2F38);
  static const Color electricEmerald = privacyGreen;
  static const Color neonLime = privacyGreen;
  static const Color electricPurple = Color(0xFF7B7294);
  static const Color softLavender = mutedLavender;
  static const Color electricLavender = accentBlue;
  static const Color lightLavender = privacyGreen;
  static const Color deepLavender = graphite;
  static const Color lemonYellow = mutedLavender;
  static const Color lemonSoft = softBlue;
  static const Color pinkAccent = privacyGreen;
  static const Color lavenderGlow = softBlue;

  // Surfaces
  static const Color primaryBg = deepCharcoal;
  static const Color secondaryBg = Color(0xFF22252C);
  static const Color cardBg = Color(0xFF22252C);
  static const Color elevatedCard = Color(0xFF2B2F38);

  // Typography
  static const Color primaryText = Color(0xFFF5F6F8);
  static const Color metallicSilver = Color(0xFFD1D5DC);
  static const Color lightSilver = Color(0xFFE6E8EC);
  static const Color mutedSilver = mistGrey;
  static const Color border = Color(0x28FFFFFF); // crisp glass hairline
  static const Color borderVariant = Color(0x3DFFFFFF);

  // Semantic Status
  static const Color success = privacyGreen;
  static const Color warning = privacyAmber;
  static const Color error = privacyRed;

  // Refined Liquid Glass Gradients (subtle, natural light transmission)
  static const LinearGradient lavenderGradient = LinearGradient(
    colors: [Color(0xFF3E4552), Color(0xFF2C313B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emeraldLimeGradient = LinearGradient(
    colors: [Color(0xFF569E87), Color(0xFF3E7E6B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient silverMetallicGradient = LinearGradient(
    colors: [Color(0xFFF7F8FA), Color(0xFFDDE2E8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkSurfaceGradient = LinearGradient(
    colors: [Color(0xD9252830), Color(0xCC1A1C22)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Light Glass Theme Tokens
  static const Color lightBg = softWhite;
  static const Color lightSurface = pureWhite;
  static const Color lightText = deepCharcoal;
  static const Color lightMutedText = Color(0xFF6B7280);
  static const Color lightBorder = Color(0xFFDDE1E7);
}
