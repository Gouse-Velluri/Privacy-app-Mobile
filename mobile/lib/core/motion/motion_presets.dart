import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import 'motion_accessibility.dart';
import 'motion_curves.dart';
import 'motion_durations.dart';
import 'motion_tokens.dart';

/// 1. SmoothSpring — spring-eased scale & opacity entrance.
class SmoothSpring extends StatelessWidget {
  final Widget child;
  final Duration duration;
  final double beginScale;

  const SmoothSpring({
    super.key,
    required this.child,
    this.duration = MotionDurations.medium,
    this.beginScale = 0.92,
  });

  @override
  Widget build(BuildContext context) {
    final reduced = MotionAccessibility.isReduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduced ? 1.0 : beginScale, end: 1.0),
      duration: reduced ? MotionDurations.instant : duration,
      curve: MotionCurves.springPop,
      builder: (_, s, c) => Transform.scale(scale: s, child: c),
      child: child,
    );
  }
}

/// 2. CinematicFade — smooth fade-in with subtle upward glide.
class CinematicFade extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const CinematicFade({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = MotionDurations.slow,
  });

  @override
  State<CinematicFade> createState() => _CinematicFadeState();
}

class _CinematicFadeState extends State<CinematicFade> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _opacity = CurvedAnimation(parent: _ctrl, curve: MotionCurves.cinematic);
    _slide = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(_opacity);
    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// 3. ScaleReveal — dramatic pop-in reveal for hero visuals and scores.
class ScaleReveal extends StatelessWidget {
  final Widget child;
  final Duration duration;
  final double from;

  const ScaleReveal({
    super.key,
    required this.child,
    this.duration = MotionDurations.medium,
    this.from = 0.86,
  });

  @override
  Widget build(BuildContext context) {
    final reduced = MotionAccessibility.isReduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduced ? 1.0 : from, end: 1.0),
      duration: reduced ? MotionDurations.instant : duration,
      curve: MotionCurves.cinematic,
      builder: (_, v, c) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.scale(scale: v, child: c),
      ),
      child: child,
    );
  }
}

/// 4. SharedElementTransition — clean Hero wrapper with consistent flight shuttle.
class SharedElementTransition extends StatelessWidget {
  final Object tag;
  final Widget child;

  const SharedElementTransition({
    super.key,
    required this.tag,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder: (_, anim, __, ___, toHero) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(
            CurvedAnimation(parent: anim, curve: MotionCurves.springPop),
          ),
          child: Material(type: MaterialType.transparency, child: toHero.widget),
        );
      },
      child: child,
    );
  }
}

/// 5. LiquidTransition — AnimatedSwitcher with fluid overshoot scale + fade.
class LiquidTransition extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const LiquidTransition({
    super.key,
    required this.child,
    this.duration = MotionDurations.medium,
  });

  @override
  Widget build(BuildContext context) {
    final reduced = MotionAccessibility.isReduced(context);
    return AnimatedSwitcher(
      duration: reduced ? MotionDurations.instant : duration,
      switchInCurve: MotionCurves.liquid,
      switchOutCurve: MotionCurves.crispExit,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(anim),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// 6. CardEntrance — staggered entrance for list and dashboard cards.
class CardEntrance extends StatelessWidget {
  final Widget child;
  final int index;

  const CardEntrance({super.key, required this.child, this.index = 0});

  @override
  Widget build(BuildContext context) {
    return CinematicFade(
      delay: MotionDurations.staggerDelay(index),
      duration: MotionDurations.medium,
      child: child,
    );
  }
}

/// 7. MagneticPress — tactile button/card wrapper with magnetic pull & haptic click.
class MagneticPress extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool enableHaptic;

  const MagneticPress({
    super.key,
    required this.child,
    this.onTap,
    this.enableHaptic = true,
  });

  @override
  State<MagneticPress> createState() => _MagneticPressState();
}

class _MagneticPressState extends State<MagneticPress> {
  bool _pressed = false;
  Offset _offset = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final reduced = MotionAccessibility.isReduced(context);
    return GestureDetector(
      onTapDown: (_) {
        if (mounted) setState(() => _pressed = true);
      },
      onTapUp: (_) {
        if (mounted) {
          setState(() {
            _pressed = false;
            _offset = Offset.zero;
          });
        }
        if (widget.onTap != null) {
          if (widget.enableHaptic) HapticFeedback.lightImpact();
          widget.onTap!();
        }
      },
      onTapCancel: () {
        if (mounted) {
          setState(() {
            _pressed = false;
            _offset = Offset.zero;
          });
        }
      },
      onPanUpdate: reduced
          ? null
          : (d) {
              if (mounted) {
                setState(() {
                  _offset = Offset(
                    (_offset.dx + d.delta.dx * 0.12)
                        .clamp(-MotionTokens.magneticOffset, MotionTokens.magneticOffset),
                    (_offset.dy + d.delta.dy * 0.12)
                        .clamp(-MotionTokens.magneticOffset, MotionTokens.magneticOffset),
                  );
                });
              }
            },
      onPanEnd: (_) {
        if (mounted) setState(() => _offset = Offset.zero);
      },
      child: AnimatedContainer(
        duration: MotionDurations.micro,
        curve: MotionCurves.snappy,
        transform: Matrix4.identity()
          ..translate(_offset.dx, _offset.dy)
          ..scale(_pressed && !reduced ? MotionTokens.pressScale : 1.0),
        transformAlignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}

/// 8. GlowPulse — ambient neon halo pulse wrapped in RepaintBoundary.
class GlowPulse extends StatefulWidget {
  final Widget child;
  final Color color;
  final double borderRadius;
  final bool active;

  const GlowPulse({
    super.key,
    required this.child,
    this.color = AppColors.electricEmerald,
    this.borderRadius = 22,
    this.active = true,
  });

  @override
  State<GlowPulse> createState() => _GlowPulseState();
}

class _GlowPulseState extends State<GlowPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: MotionDurations.pulse);
    if (widget.active) _ctrl.repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MotionAccessibility.isReduced(context);
    if (reduced || !widget.active) return widget.child;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, c) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.14 + 0.18 * _ctrl.value),
                blurRadius: 16 + 12 * _ctrl.value,
                spreadRadius: -3,
              ),
            ],
          ),
          child: c,
        ),
        child: widget.child,
      ),
    );
  }
}

/// 9. ParallaxMotion — subtle floating parallax depth wrapper.
class ParallaxMotion extends StatefulWidget {
  final Widget child;
  final double amplitude;

  const ParallaxMotion({
    super.key,
    required this.child,
    this.amplitude = 5.0,
  });

  @override
  State<ParallaxMotion> createState() => _ParallaxMotionState();
}

class _ParallaxMotionState extends State<ParallaxMotion> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: MotionDurations.orbit)..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MotionAccessibility.isReduced(context)) return widget.child;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, c) {
          final dy = math.sin(_ctrl.value * 2 * math.pi) * widget.amplitude;
          return Transform.translate(offset: Offset(0, dy), child: c);
        },
        child: widget.child,
      ),
    );
  }
}

/// 10. MorphingTransition — smooth size + shape morphing wrapper.
class MorphingTransition extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const MorphingTransition({
    super.key,
    required this.child,
    this.duration = MotionDurations.normal,
  });

  @override
  Widget build(BuildContext context) {
    final reduced = MotionAccessibility.isReduced(context);
    return AnimatedSize(
      duration: reduced ? MotionDurations.instant : duration,
      curve: MotionCurves.springPop,
      alignment: Alignment.topCenter,
      child: child,
    );
  }
}
