import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'motion_durations.dart';

enum MotionPerformanceMode { high, balanced, powerSaving }

class MotionConfig {
  final MotionPerformanceMode mode;
  final bool osReducedMotion;

  const MotionConfig({
    this.mode = MotionPerformanceMode.high,
    this.osReducedMotion = false,
  });

  bool get isReduced => osReducedMotion || mode == MotionPerformanceMode.powerSaving;
  bool get allowParticles => !isReduced && mode == MotionPerformanceMode.high;
  bool get allowContinuousFloat => !isReduced;
  bool get allowBlurEffects => mode != MotionPerformanceMode.powerSaving;
  bool get allowTilt3D => !isReduced;

  Duration get transitionDuration => isReduced
      ? const Duration(milliseconds: 120)
      : mode == MotionPerformanceMode.balanced
          ? MotionDurations.fast
          : MotionDurations.normal;
}

class MotionModeNotifier extends StateNotifier<MotionPerformanceMode> {
  MotionModeNotifier() : super(MotionPerformanceMode.high);
  void setMode(MotionPerformanceMode mode) => state = mode;
}

final motionModeProvider = StateNotifierProvider<MotionModeNotifier, MotionPerformanceMode>(
  (ref) => MotionModeNotifier(),
);

/// Accessibility-aware helper honoring both in-app performance mode and OS reduced motion.
class MotionAccessibility {
  MotionAccessibility._();

  static bool isReduced(BuildContext context, [WidgetRef? ref]) {
    final osReduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (ref == null) return osReduced;
    return osReduced || ref.watch(motionModeProvider) == MotionPerformanceMode.powerSaving;
  }

  static Duration scaleDuration(BuildContext context, Duration base, [WidgetRef? ref]) {
    if (isReduced(context, ref)) {
      return Duration(milliseconds: (base.inMilliseconds * 0.35).round().clamp(60, 140));
    }
    return base;
  }
}

MotionConfig effectiveMotionConfig(BuildContext context, WidgetRef ref) {
  final mode = ref.watch(motionModeProvider);
  final osReduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return MotionConfig(mode: mode, osReducedMotion: osReduced);
}
