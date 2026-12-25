import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
  Duration get transitionDuration => isReduced
      ? const Duration(milliseconds: 120)
      : mode == MotionPerformanceMode.balanced
          ? const Duration(milliseconds: 220)
          : const Duration(milliseconds: 300);
}

class MotionModeNotifier extends StateNotifier<MotionPerformanceMode> {
  MotionModeNotifier() : super(MotionPerformanceMode.high);
  void setMode(MotionPerformanceMode mode) => state = mode;
}

final motionModeProvider = StateNotifierProvider<MotionModeNotifier, MotionPerformanceMode>(
  (ref) => MotionModeNotifier(),
);

MotionConfig effectiveMotionConfig(BuildContext context, WidgetRef ref) {
  final mode = ref.watch(motionModeProvider);
  final osReduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return MotionConfig(mode: mode, osReducedMotion: osReduced);
}

CustomTransitionPage<T> buildPgPage<T>({
  required LocalKey key,
  required Widget child,
  bool reducedMotion = false,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: reducedMotion ? const Duration(milliseconds: 120) : const Duration(milliseconds: 260),
    reverseTransitionDuration: reducedMotion ? const Duration(milliseconds: 100) : const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (reducedMotion || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
        return FadeTransition(opacity: animation, child: child);
      }
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}
