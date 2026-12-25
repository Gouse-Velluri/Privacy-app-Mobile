import 'package:flutter/material.dart';

/// PrivacyGuard AI Visual Identity:
/// Electric Lavender × Jet Black × Metallic Silver
class AppColors {
  AppColors._();

  // Brand Accents
  static const Color electricLavender = Color(0xFFA855F7);
  static const Color lightLavender = Color(0xFFC084FC);
  static const Color deepLavender = Color(0xFF9333EA);
  static const Color lavenderGlow = Color(0xFFA855F7);

  // Jet Black Surfaces
  static const Color primaryBg = Color(0xFF050507);
  static const Color secondaryBg = Color(0xFF09090D);
  static const Color cardBg = Color(0xFF15151C);
  static const Color elevatedCard = Color(0xFF1D1D26);

  // Metallic Silver & Text
  static const Color primaryText = Color(0xFFF8FAFC);
  static const Color metallicSilver = Color(0xFFC0C0C0);
  static const Color lightSilver = Color(0xFFE5E7EB);
  static const Color mutedSilver = Color(0xFF92929D);
  static const Color border = Color(0xFF30303A);

  // Semantic Status
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);

  // Gradients
  static const LinearGradient lavenderGradient = LinearGradient(
    colors: [electricLavender, deepLavender],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient silverMetallicGradient = LinearGradient(
    colors: [lightSilver, metallicSilver, Color(0xFF8A8A96)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkSurfaceGradient = LinearGradient(
    colors: [elevatedCard, cardBg],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
