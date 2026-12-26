import 'package:flutter/material.dart';

/// Unified motion curves for gaming-grade fluidity and responsiveness.
class MotionCurves {
  MotionCurves._();

  static const Curve smoothOut = Curves.easeOutCubic;
  static const Curve smoothInOut = Curves.easeInOutCubic;
  static const Curve crispExit = Curves.easeInCubic;
  static const Curve springPop = Curves.easeOutBack;
  static const Curve cinematic = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve snappy = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve liquid = Cubic(0.34, 1.56, 0.64, 1.0);
  static const Curve gentleFloat = Curves.easeInOutSine;
}
