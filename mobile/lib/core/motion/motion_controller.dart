import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'motion_tokens.dart';

/// Convenience wrapper for spring-driven animation controllers with safe disposal.
class PgSpringController {
  final AnimationController controller;

  PgSpringController({
    required TickerProvider vsync,
    double initialValue = 0.0,
    double lowerBound = 0.0,
    double upperBound = 1.0,
    Duration duration = const Duration(milliseconds: 420),
  }) : controller = AnimationController(
          vsync: vsync,
          value: initialValue,
          lowerBound: lowerBound,
          upperBound: upperBound,
          duration: duration,
        );

  TickerFuture springTo(
    double target, {
    double velocity = 0.0,
    SpringDescription description = MotionTokens.smoothSpringDesc,
  }) {
    final simulation = SpringSimulation(description, controller.value, target, velocity);
    return controller.animateWith(simulation);
  }

  void dispose() => controller.dispose();
}
