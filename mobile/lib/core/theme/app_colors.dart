import 'package:flutter/material.dart';

/// Privacy AI — Sky Blue × Royal Blue × Yellow × White × Navy Palette
class AppColors {
  AppColors._();

  // Requested Privacy AI Colour System
  static const Color skyBlue = Color(0xFF38BDF8);
  static const Color royalBlue = Color(0xFF2563EB);
  static const Color accentYellow = Color(0xFFFACC15);
  static const Color pureWhite = Color(0xFFF8FAFC);
  static const Color navy = Color(0xFF0B2545);

  // Supporting Light Surfaces & Typography
  static const Color softWhite = Color(0xFFF8FAFC);
  static const Color silver = Color(0xFFE2E8F0);
  static const Color graphite = Color(0xFF334155);
  static const Color deepCharcoal = navy;
  static const Color mistGrey = Color(0xFF64748B);
  static const Color softBlue = Color(0xFFE0F2FE);
  static const Color mutedLavender = Color(0xFFFEF9C3);

  // Restrained Teal / Emerald for Privacy & Security Success Indicators
  static const Color privacyGreen = Color(0xFF0D9488); // elegant teal
  static const Color privacyAmber = Color(0xFFD97706);
  static const Color privacyRed = Color(0xFFDC2626);
  static const Color accentBlue = royalBlue;

  // Backward-compatible aliases across all modules
  static const Color deepBlack = navy;
  static const Color darkCharcoal = Color(0xFF1E293B);
  static const Color surfaceElevated = Color(0xFF1E3A5F);
  static const Color electricEmerald = privacyGreen;
  static const Color neonLime = accentYellow;
  static const Color electricPurple = royalBlue;
  static const Color softLavender = softBlue;
  static const Color electricLavender = royalBlue;
  static const Color lightLavender = skyBlue;
  static const Color deepLavender = navy;
  static const Color lemonYellow = accentYellow;
  static const Color lemonSoft = Color(0xFFFEF9C3);
  static const Color pinkAccent = accentYellow;
  static const Color lavenderGlow = skyBlue;

  // Surfaces
  static const Color primaryBg = softWhite;
  static const Color secondaryBg = softBlue;
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color elevatedCard = Color(0xFFFFFFFF);

  // Typography
  static const Color primaryText = navy;
  static const Color metallicSilver = Color(0xFF334155);
  static const Color lightSilver = Color(0xFF1E293B);
  static const Color mutedSilver = mistGrey;
  static const Color border = Color(0xFFBAE6FD);
  static const Color borderVariant = Color(0xFF93C5FD);

  // Semantic Status
  static const Color success = privacyGreen;
  static const Color warning = privacyAmber;
  static const Color error = privacyRed;

  // Gradients (Royal Blue -> Sky Blue)
  static const LinearGradient lavenderGradient = LinearGradient(
    colors: [royalBlue, skyBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emeraldLimeGradient = LinearGradient(
    colors: [royalBlue, skyBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient silverMetallicGradient = LinearGradient(
    colors: [Color(0xFFFEF08A), accentYellow],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkSurfaceGradient = LinearGradient(
    colors: [Color(0xE6FFFFFF), Color(0xCCE0F2FE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Light Glass Theme Tokens
  static const Color lightBg = softWhite;
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = navy;
  static const Color lightMutedText = mistGrey;
  static const Color lightBorder = Color(0xFFBAE6FD);
}
