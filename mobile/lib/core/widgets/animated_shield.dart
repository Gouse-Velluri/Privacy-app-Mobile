import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Interactive 3D Privacy Shield with Holographic Scanning Rings,
/// Orbiting Particles, Neural Network Nodes, and 3D Tilt Perspective.
class PrivacyShield3D extends StatefulWidget {
  final double size;
  final bool animate;
  final bool pulseFast;
  final bool interactiveTilt;
  final Color accentColor;

  const PrivacyShield3D({
    super.key,
    this.size = 140,
    this.animate = true,
    this.pulseFast = false,
    this.interactiveTilt = true,
    this.accentColor = AppColors.electricEmerald,
  });

  @override
  State<PrivacyShield3D> createState() => _PrivacyShield3DState();
}

class _PrivacyShield3DState extends State<PrivacyShield3D> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  Offset _tilt = Offset.zero;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.pulseFast ? 1500 : 3200),
    );
    if (widget.animate) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant PrivacyShield3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.animate && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget shield = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = widget.animate ? _ctrl.value : 0.35;
          final dy = widget.animate ? math.sin(t * 2 * math.pi) * 5.0 : 0.0;
          final autoYaw = widget.animate ? math.sin(t * 2 * math.pi) * 0.09 : 0.0;
          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..rotateX(_tilt.dy * 0.25)
            ..rotateY(autoYaw + _tilt.dx * 0.28);

          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform(
              alignment: Alignment.center,
              transform: matrix,
              child: CustomPaint(
                size: Size.square(widget.size),
                painter: _Shield3DPainter(
                  progress: t,
                  accentColor: widget.accentColor,
                  showParticles: widget.animate,
                ),
              ),
            ),
          );
        },
      ),
    );

    if (widget.interactiveTilt) {
      shield = GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _tilt = Offset(
              (_tilt.dx + details.delta.dx * 0.015).clamp(-1.0, 1.0),
              (_tilt.dy - details.delta.dy * 0.015).clamp(-1.0, 1.0),
            );
          });
        },
        onPanEnd: (_) => setState(() => _tilt = Offset.zero),
        child: shield,
      );
    }

    return shield;
  }
}

/// Backward-compatible alias used across existing screens.
class AnimatedShield extends StatelessWidget {
  final double size;
  final bool animate;
  final bool pulseFast;

  const AnimatedShield({
    super.key,
    this.size = 132,
    this.animate = true,
    this.pulseFast = false,
  });

  @override
  Widget build(BuildContext context) {
    return PrivacyShield3D(size: size, animate: animate, pulseFast: pulseFast);
  }
}

/// Backward-compatible alias for Splash & Login hero logo (now powered by PrivacyShield3D).
class AnimatedHeroLogo extends StatelessWidget {
  final double size;
  final bool animate;

  const AnimatedHeroLogo({super.key, this.size = 180, this.animate = true});

  @override
  Widget build(BuildContext context) {
    return PrivacyShield3D(size: size, animate: animate, pulseFast: false);
  }
}

/// Backward-compatible alias for AI prediction loading shield.
class LoadingShield extends StatelessWidget {
  final double size;
  final bool reducedMotion;

  const LoadingShield({super.key, this.size = 148, this.reducedMotion = false});

  @override
  Widget build(BuildContext context) {
    return PrivacyShield3D(
      size: size,
      animate: !reducedMotion,
      pulseFast: true,
      accentColor: AppColors.neonLime,
    );
  }
}

class _Shield3DPainter extends CustomPainter {
  final double progress;
  final Color accentColor;
  final bool showParticles;

  _Shield3DPainter({
    required this.progress,
    required this.accentColor,
    required this.showParticles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final phase = progress * 2 * math.pi;
    final pulse = 0.5 + 0.5 * math.sin(phase);

    // 1. Dual ambient aura (Electric Emerald + Electric Purple)
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: 0.28 + 0.14 * pulse),
          AppColors.electricPurple.withValues(alpha: 0.14 * (1 - pulse * 0.4)),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: w * 0.54));
    canvas.drawCircle(Offset(cx, cy), w * 0.54, auraPaint);

    // 2. Rotating orbital scanning ring
    final ringRect = Rect.fromCircle(center: Offset(cx, cy), radius: w * 0.46);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.014
      ..shader = SweepGradient(
        colors: [
          Colors.transparent,
          accentColor.withValues(alpha: 0.8),
          AppColors.neonLime.withValues(alpha: 0.9),
          AppColors.electricPurple.withValues(alpha: 0.7),
          Colors.transparent,
        ],
        transform: GradientRotation(phase),
      ).createShader(ringRect);
    canvas.drawOval(ringRect, ringPaint);

    // 3. Shield geometry (outer bevel + deep charcoal body)
    final shield = Path()
      ..moveTo(cx, h * 0.09)
      ..lineTo(w * 0.85, h * 0.23)
      ..cubicTo(w * 0.85, h * 0.58, w * 0.71, h * 0.80, cx, h * 0.92)
      ..cubicTo(w * 0.29, h * 0.80, w * 0.15, h * 0.58, w * 0.15, h * 0.23)
      ..close();

    // Soft drop shadow
    canvas.drawPath(
      shield.shift(Offset(0, h * 0.03)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF1D2332), Color(0xFF090B10)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(shield, bodyPaint);

    // Holographic diagonal sheen sweep
    canvas.save();
    canvas.clipPath(shield);
    final sheenX = -w * 0.5 + progress * w * 2.0;
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: 0.10),
          accentColor.withValues(alpha: 0.14),
          Colors.transparent,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(sheenX, 0, w * 0.45, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), sheenPaint);
    canvas.restore();

    // Metallic rim with animated neon highlight
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.034
      ..shader = LinearGradient(
        colors: [
          AppColors.lightSilver,
          accentColor,
          AppColors.electricPurple,
          AppColors.lightSilver,
        ],
        stops: [0.0, (progress * 0.6 + 0.15).clamp(0.1, 0.7), 0.85, 1.0],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(shield, rimPaint);

    // 4. Neural network nodes & connections
    final nodes = [
      Offset(cx, h * 0.33),
      Offset(cx - w * 0.15, h * 0.47),
      Offset(cx + w * 0.15, h * 0.47),
      Offset(cx, h * 0.55),
      Offset(cx - w * 0.13, h * 0.68),
      Offset(cx + w * 0.13, h * 0.68),
      Offset(cx, h * 0.76),
    ];
    final edges = [
      [0, 1],
      [0, 2],
      [0, 3],
      [1, 3],
      [2, 3],
      [1, 4],
      [2, 5],
      [3, 4],
      [3, 5],
      [4, 6],
      [5, 6],
    ];

    final linePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.48 + 0.35 * pulse)
      ..strokeWidth = w * 0.015
      ..strokeCap = StrokeCap.round;

    for (final e in edges) {
      canvas.drawLine(nodes[e[0]], nodes[e[1]], linePaint);
    }

    for (var i = 0; i < nodes.length; i++) {
      final active = ((progress * nodes.length).floor() == i);
      final nodeColor = active ? AppColors.neonLime : accentColor;
      canvas.drawCircle(
        nodes[i],
        w * (active ? 0.036 : 0.025),
        Paint()..color = nodeColor,
      );
      if (active) {
        canvas.drawCircle(
          nodes[i],
          w * 0.06,
          Paint()..color = AppColors.neonLime.withValues(alpha: 0.28),
        );
      }
    }

    // 5. Lightweight orbiting particles
    if (showParticles) {
      for (var i = 0; i < 4; i++) {
        final angle = phase + (i * math.pi / 2);
        final px = cx + math.cos(angle) * (w * 0.45);
        final py = cy + math.sin(angle) * (h * 0.45);
        canvas.drawCircle(
          Offset(px, py),
          w * 0.018,
          Paint()..color = (i.isEven ? AppColors.neonLime : AppColors.electricPurple).withValues(alpha: 0.85),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Shield3DPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.accentColor != accentColor;
}
