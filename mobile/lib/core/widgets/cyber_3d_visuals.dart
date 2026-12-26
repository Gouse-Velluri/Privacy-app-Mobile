import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../motion/motion_accessibility.dart';
import '../motion/motion_durations.dart';
import '../motion/motion_tokens.dart';
import '../theme/app_colors.dart';

/// Gesture-driven 3D perspective tilt card wrapper for hero/featured widgets.
class TiltCard3D extends StatefulWidget {
  final Widget child;
  final double maxTilt;

  const TiltCard3D({
    super.key,
    required this.child,
    this.maxTilt = MotionTokens.maxTiltRadians,
  });

  @override
  State<TiltCard3D> createState() => _TiltCard3DState();
}

class _TiltCard3DState extends State<TiltCard3D> {
  Offset _tilt = Offset.zero;

  @override
  Widget build(BuildContext context) {
    if (MotionAccessibility.isReduced(context)) return widget.child;
    return GestureDetector(
      onPanUpdate: (d) {
        if (mounted) {
          setState(() {
            _tilt = Offset(
              (_tilt.dx + d.delta.dx * 0.008).clamp(-1.0, 1.0),
              (_tilt.dy - d.delta.dy * 0.008).clamp(-1.0, 1.0),
            );
          });
        }
      },
      onPanEnd: (_) {
        if (mounted) setState(() => _tilt = Offset.zero);
      },
      child: AnimatedContainer(
        duration: MotionDurations.micro,
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, MotionTokens.perspectiveDepth)
          ..rotateX(_tilt.dy * widget.maxTilt)
          ..rotateY(_tilt.dx * widget.maxTilt),
        child: widget.child,
      ),
    );
  }
}

/// Rotating 3D holographic AI core with counter-rotating orbital rings.
class HolographicCore3D extends StatefulWidget {
  final double size;
  final Color primaryColor;
  final Color secondaryColor;

  const HolographicCore3D({
    super.key,
    this.size = 160,
    this.primaryColor = AppColors.electricEmerald,
    this.secondaryColor = AppColors.electricPurple,
  });

  @override
  State<HolographicCore3D> createState() => _HolographicCore3DState();
}

class _HolographicCore3DState extends State<HolographicCore3D>
    with SingleTickerProviderStateMixin {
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
    final reduced = MotionAccessibility.isReduced(context);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => CustomPaint(
          size: Size.square(widget.size),
          painter: _HolographicCorePainter(
            progress: reduced ? 0.25 : _ctrl.value,
            primary: widget.primaryColor,
            secondary: widget.secondaryColor,
          ),
        ),
      ),
    );
  }
}

class _HolographicCorePainter extends CustomPainter {
  final double progress;
  final Color primary;
  final Color secondary;

  _HolographicCorePainter({
    required this.progress,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final phase = progress * 2 * math.pi;

    // Ambient energy glow
    canvas.drawCircle(
      c,
      size.width * 0.48,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primary.withValues(alpha: 0.24),
            secondary.withValues(alpha: 0.14),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.48)),
    );

    // Outer counter-rotating ring
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(phase);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: size.width * 0.41),
      0,
      math.pi * 1.4,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = primary.withValues(alpha: 0.85),
    );
    canvas.rotate(-phase * 2.2);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: size.width * 0.31),
      0.4,
      math.pi * 1.15,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..color = secondary.withValues(alpha: 0.88),
    );
    canvas.rotate(phase * 1.6);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: size.width * 0.22),
      0.8,
      math.pi * 0.9,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = AppColors.neonLime.withValues(alpha: 0.9),
    );
    canvas.restore();

    // Inner core sphere
    final pulse = 0.88 + 0.12 * math.sin(phase * 2);
    canvas.drawCircle(
      c,
      size.width * 0.13 * pulse,
      Paint()
        ..shader = RadialGradient(
          colors: [AppColors.neonLime, primary, secondary],
        ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.14)),
    );

    // Orbiting data nodes
    for (var i = 0; i < 6; i++) {
      final a = phase + i * (math.pi / 3);
      final r = size.width * (i.isEven ? 0.36 : 0.27);
      final p = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      canvas.drawCircle(
        p,
        i.isEven ? 3.2 : 2.4,
        Paint()..color = i.isEven ? AppColors.neonLime : primary,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HolographicCorePainter old) => old.progress != progress;
}

/// Moving emerald/lime laser scanning line overlay.
class ScanningLineOverlay extends StatefulWidget {
  final Color color;
  const ScanningLineOverlay({super.key, this.color = AppColors.electricEmerald});

  @override
  State<ScanningLineOverlay> createState() => _ScanningLineOverlayState();
}

class _ScanningLineOverlayState extends State<ScanningLineOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MotionAccessibility.isReduced(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Align(
            alignment: Alignment(0, -1 + 2 * _ctrl.value),
            child: Container(
              height: 2.5,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    widget.color,
                    AppColors.neonLime,
                    widget.color,
                    Colors.transparent,
                  ],
                ),
                boxShadow: [
                  BoxShadow(color: widget.color.withValues(alpha: 0.7), blurRadius: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Camera lens-inspired 3D iris animation with focus rings.
class CameraLens3D extends StatefulWidget {
  final double size;
  const CameraLens3D({super.key, this.size = 110});

  @override
  State<CameraLens3D> createState() => _CameraLens3DState();
}

class _CameraLens3DState extends State<CameraLens3D> with SingleTickerProviderStateMixin {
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
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => CustomPaint(
          size: Size.square(widget.size),
          painter: _LensPainter(_ctrl.value),
        ),
      ),
    );
  }
}

class _LensPainter extends CustomPainter {
  final double t;
  _LensPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF1F2937), Color(0xFF090B10)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..color = AppColors.electricEmerald.withValues(alpha: 0.75),
    );
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(t * 2 * math.pi);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r * 0.74),
      0,
      math.pi * 1.2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = AppColors.neonLime,
    );
    canvas.restore();
    canvas.drawCircle(
      c,
      r * 0.34,
      Paint()
        ..shader = const RadialGradient(
          colors: [AppColors.electricPurple, Color(0xFF090B10)],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.34)),
    );
  }

  @override
  bool shouldRepaint(covariant _LensPainter old) => old.t != t;
}
