import 'package:flutter/material.dart';

/// PrivacyGuard AI — Stitch Design System Tokens
/// Matches Stitch tailwind.config.js across all 24+ screens.
class AppColors {
  AppColors._();

  // Stitch Primary & Secondary Accents
  static const Color electricLavender = Color(0xFF9D6BFF); // Stitch 'primary'
  static const Color lightLavender = Color(0xFFEADDFF);    // Stitch 'on-primary-container'
  static const Color deepLavender = Color(0xFF3F008E);     // Stitch 'primary-container'
  static const Color pinkAccent = Color(0xFFFF4D9D);       // Stitch 'secondary'
  static const Color lavenderGlow = Color(0xFF9D6BFF);

  // Stitch Dark Surfaces
  static const Color primaryBg = Color(0xFF09090D);        // Stitch 'surface'
  static const Color secondaryBg = Color(0xFF101016);      // Stitch 'surface-container-low'
  static const Color cardBg = Color(0xFF171721);           // Stitch 'surface-container'
  static const Color elevatedCard = Color(0xFF20202E);     // Stitch 'surface-container-high'

  // Stitch Text & Borders
  static const Color primaryText = Color(0xFFF8F7FC);      // Stitch 'on-surface'
  static const Color metallicSilver = Color(0xFFB4ADC7);   // Stitch 'on-surface-variant'
  static const Color lightSilver = Color(0xFFF8F7FC);
  static const Color mutedSilver = Color(0xFFB4ADC7);
  static const Color border = Color(0xFF2D293B);           // Stitch 'outline'
  static const Color borderVariant = Color(0xFF433E57);    // Stitch 'outline-variant'

  // Stitch Semantic Status
  static const Color success = Color(0xFF22C58B);          // Stitch 'success'
  static const Color warning = Color(0xFFF5B942);          // Stitch 'warning'
  static const Color error = Color(0xFFF05B67);            // Stitch 'danger'

  // Stitch Gradients
  static const LinearGradient lavenderGradient = LinearGradient(
    colors: [Color(0xFF9D6BFF), Color(0xFF7B42F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient silverMetallicGradient = LinearGradient(
    colors: [Color(0xFFF8F7FC), Color(0xFFB4ADC7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkSurfaceGradient = LinearGradient(
    colors: [Color(0xFF171721), Color(0xFF101016)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
