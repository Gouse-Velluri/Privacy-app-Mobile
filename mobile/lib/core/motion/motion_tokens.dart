import 'package:flutter/material.dart';

/// Centralized duration tokens for PrivacyGuard AI's Motion Engine.
class MotionDurations {
  MotionDurations._();

  static const Duration instant = Duration(milliseconds: 90);
  static const Duration micro = Duration(milliseconds: 140);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration medium = Duration(milliseconds: 420);
  static const Duration slow = Duration(milliseconds: 580);
  static const Duration cinematic = Duration(milliseconds: 780);
  static const Duration pulse = Duration(milliseconds: 1800);
  static const Duration orbit = Duration(milliseconds: 3600);
  static const Duration ambient = Duration(seconds: 12);

  static Duration staggerDelay(int index, {int stepMs = 55, int maxMs = 385}) {
    return Duration(milliseconds: (index * stepMs).clamp(0, maxMs));
  }
}

/// Centralized spatial, scale, tilt, and glow tokens.
class MotionTokens {
  MotionTokens._();

  static const double pressScale = 0.965;
  static const double magneticOffset = 4.0;
  static const double cardEntranceOffsetY = 0.06;
  static const double pageSlideOffsetX = 0.05;
  static const double maxTiltRadians = 0.16;
  static const double perspectiveDepth = 0.0014;
  static const double defaultGlowRadius = 22.0;
  static const double glowSpread = -3.0;
  static const double blurSigmaLight = 10.0;
  static const double blurSigmaMedium = 14.0;
  static const double blurSigmaHeavy = 18.0;

  static const double springStiffness = 260.0;
  static const double springDamping = 22.0;
  static const double springMass = 1.0;

  static const SpringDescription smoothSpringDesc = SpringDescription(
    mass: springMass,
    stiffness: springStiffness,
    damping: springDamping,
  );
}
