import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../motion/motion_accessibility.dart';
import '../theme/app_colors.dart';

/// Native Apple Liquid Glass floating sphere with rotating thin glass rings,
/// gentle liquid morphing, soft-blue/lavender reflections, and inner shield.
class LiquidGlassSphere extends StatefulWidget {
  final double size;
  final bool showShield;

  const LiquidGlassSphere({
    super.key,
    this.size = 156,
    this.showShield = true,
  });

  @override
  State<LiquidGlassSphere> createState() => _LiquidGlassSphereState();
}

class _LiquidGlassSphereState extends State<LiquidGlassSphere>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    )..repeat();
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
          painter: _LiquidGlassSpherePainter(
            progress: reduced ? 0.25 : _ctrl.value,
            showShield: widget.showShield,
          ),
        ),
      ),
    );
  }
}

class _LiquidGlassSpherePainter extends CustomPainter {
  final double progress;
  final bool showShield;

  _LiquidGlassSpherePainter({
    required this.progress,
    required this.showShield,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final c = Offset(cx, cy);
    final phase = progress * 2 * math.pi;
    final morph = 1.0 + math.sin(phase) * 0.03;
    final r = size.width * 0.30 * morph;

    // 1. Soft studio shadow / ambient soft-blue & muted lavender refraction
    canvas.drawCircle(
      c,
      size.width * 0.45,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.softBlue.withValues(alpha: 0.26),
            AppColors.mutedLavender.withValues(alpha: 0.16),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.46)),
    );

    // 2. Thin rotating transparent glass orbital rings
    for (var i = 0; i < 3; i++) {
      final speed = i == 0 ? 1.0 : (i == 1 ? -1.4 : 0.7);
      final ringW = size.width * (0.76 - i * 0.08);
      final ringH = size.height * (0.34 + i * 0.06);
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(phase * speed + i * 0.9);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: ringW, height: ringH),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = (i.isEven ? Colors.white : AppColors.softBlue)
              .withValues(alpha: 0.42 - i * 0.08),
      );
      canvas.restore();
    }

    // 3. Liquid-glass sphere body with realistic refraction gradient
    final sphereRect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.32, -0.36),
          radius: 0.95,
          colors: [
            Colors.white.withValues(alpha: 0.78),
            AppColors.softBlue.withValues(alpha: 0.42),
            AppColors.mutedLavender.withValues(alpha: 0.34),
            AppColors.graphite.withValues(alpha: 0.24),
          ],
          stops: const [0.0, 0.38, 0.72, 1.0],
        ).createShader(sphereRect),
    );

    // Polished silver rim
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: 0.65),
    );

    // Soft curved specular reflection
    final highlightOffset = Offset(
      cx - r * 0.32 + math.sin(phase) * 3,
      cy - r * 0.34 + math.cos(phase) * 2,
    );
    canvas.drawOval(
      Rect.fromCenter(center: highlightOffset, width: r * 0.44, height: r * 0.20),
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );

    // 4. Inner translucent glass privacy shield
    if (showShield) {
      final sw = r * 0.64;
      final sh = r * 0.74;
      final shield = Path()
        ..moveTo(cx, cy - sh * 0.52)
        ..lineTo(cx + sw * 0.5, cy - sh * 0.26)
        ..cubicTo(cx + sw * 0.5, cy + sh * 0.2, cx + sw * 0.3, cy + sh * 0.44, cx, cy + sh * 0.56)
        ..cubicTo(cx - sw * 0.3, cy + sh * 0.44, cx - sw * 0.5, cy + sh * 0.2, cx - sw * 0.5, cy - sh * 0.26)
        ..close();

      canvas.drawPath(
        shield,
        Paint()..color = Colors.white.withValues(alpha: 0.36 + 0.12 * math.sin(phase)),
      );
      canvas.drawPath(
        shield,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white.withValues(alpha: 0.88),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassSpherePainter old) => old.progress != progress;
}
