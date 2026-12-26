import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'motion_curves.dart';
import 'motion_durations.dart';
import 'motion_tokens.dart';

/// Standard PrivacyGuard AI page transition (smooth fade + subtle slide + scale).
CustomTransitionPage<T> buildPgPage<T>({
  required LocalKey key,
  required Widget child,
  bool reducedMotion = false,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: reducedMotion ? const Duration(milliseconds: 120) : MotionDurations.normal,
    reverseTransitionDuration: reducedMotion ? const Duration(milliseconds: 100) : MotionDurations.fast,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (reducedMotion || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
        return FadeTransition(opacity: animation, child: child);
      }
      final curved = CurvedAnimation(
        parent: animation,
        curve: MotionCurves.cinematic,
        reverseCurve: MotionCurves.crispExit,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(MotionTokens.pageSlideOffsetX, 0),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.982, end: 1.0).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

/// Liquid spring-overshoot page transition for hero/modal-style flows.
CustomTransitionPage<T> liquidTransitionPage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: MotionDurations.medium,
    reverseTransitionDuration: MotionDurations.fast,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        return FadeTransition(opacity: animation, child: child);
      }
      final curved = CurvedAnimation(parent: animation, curve: MotionCurves.liquid);
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: MotionCurves.smoothOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.93, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Morphing vertical reveal page transition for analysis & report screens.
CustomTransitionPage<T> morphingTransitionPage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: MotionDurations.medium,
    reverseTransitionDuration: MotionDurations.fast,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        return FadeTransition(opacity: animation, child: child);
      }
      final curved = CurvedAnimation(parent: animation, curve: MotionCurves.snappy);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Scale reveal transition for prediction results & celebration views.
CustomTransitionPage<T> scaleRevealPage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: MotionDurations.medium,
    reverseTransitionDuration: MotionDurations.fast,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        return FadeTransition(opacity: animation, child: child);
      }
      final curved = CurvedAnimation(parent: animation, curve: MotionCurves.cinematic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}
