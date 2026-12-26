import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Interactive 3D-styled Cyber Guardian Lobby Character.
/// Supports horizontal drag-to-rotate, idle breathing, holographic shield,
/// glowing armour seams, pedestal ring, and touch ripple feedback.
class CyberGuardian3D extends StatefulWidget {
  final double height;
  final Color accentColor;
  final VoidCallback? onTap;

  const CyberGuardian3D({
    super.key,
    this.height = 250,
    this.accentColor = const Color(0xFF00F0A0),
    this.onTap,
  });

  @override
  State<CyberGuardian3D> createState() => _CyberGuardian3DState();
}

class _CyberGuardian3DState extends State<CyberGuardian3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idleCtrl;
  double _yaw = 0.0;
  bool _tapped = false;

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat();
  }

  @override
  void dispose() {
    _idleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          _yaw = (_yaw + details.delta.dx * 0.012).clamp(-0.65, 0.65);
        });
      },
      onHorizontalDragEnd: (_) {
        setState(() => _yaw = 0.0);
      },
      onTapDown: (_) => setState(() => _tapped = true),
      onTapUp: (_) {
        HapticFeedback.lightImpact();
        setState(() => _tapped = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _tapped = false),
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _idleCtrl,
          builder: (_, __) {
            final t = _idleCtrl.value * 2 * math.pi;
            final breathe = math.sin(t) * 4.0;
            final autoYaw = math.sin(t * 0.5) * 0.08;
            return AnimatedScale(
              scale: _tapped ? 0.96 : 1.0,
              duration: const Duration(milliseconds: 120),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(_yaw + autoYaw),
                child: SizedBox(
                  width: widget.height * 0.9,
                  height: widget.height,
                  child: CustomPaint(
                    painter: _CyberGuardianPainter(
                      breathe: breathe,
                      phase: t,
                      accent: widget.accentColor,
                      yaw: _yaw,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CyberGuardianPainter extends CustomPainter {
  final double breathe;
  final double phase;
  final Color accent;
  final double yaw;

  _CyberGuardianPainter({
    required this.breathe,
    required this.phase,
    required this.accent,
    required this.yaw,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // 1. Atmospheric backlight halo
    canvas.drawCircle(
      Offset(cx, h * 0.44),
      w * 0.46,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: 0.24),
            const Color(0xFF9B5CFF).withValues(alpha: 0.14),
            Colors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, h * 0.44), radius: w * 0.48)),
    );

    // 2. Gaming Lobby 3D Pedestal Rings
    final pedRect = Rect.fromCenter(center: Offset(cx, h * 0.89), width: w * 0.84, height: h * 0.13);
    canvas.drawOval(
      pedRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = accent.withValues(alpha: 0.75),
    );
    final innerPed = Rect.fromCenter(center: Offset(cx, h * 0.89), width: w * 0.62, height: h * 0.085);
    canvas.drawOval(
      innerPed,
      Paint()
        ..shader = RadialGradient(
          colors: [accent.withValues(alpha: 0.35), Colors.transparent],
        ).createShader(innerPed),
    );

    // Floating energy particles
    for (var i = 0; i < 8; i++) {
      final px = cx + math.cos(phase + i * 0.8) * (w * 0.37);
      final py = h * 0.18 + ((i * 29 + phase * 18) % (h * 0.66));
      canvas.drawCircle(
        Offset(px, py),
        i.isEven ? 2.4 : 1.7,
        Paint()..color = (i.isEven ? accent : const Color(0xFFD5FF63)).withValues(alpha: 0.75),
      );
    }

    // Character vertical offset from breathing
    final by = breathe;

    // 3. Legs / Tactical Cyber Boots
    final armourPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF283044), Color(0xFF121620)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final leftLeg = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - w * 0.17, h * 0.60, w * 0.13, h * 0.27),
      const Radius.circular(12),
    );
    final rightLeg = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx + w * 0.04, h * 0.60, w * 0.13, h * 0.27),
      const Radius.circular(12),
    );
    canvas.drawRRect(leftLeg, armourPaint);
    canvas.drawRRect(rightLeg, armourPaint);

    // Knee glowing joints
    canvas.drawCircle(Offset(cx - w * 0.105, h * 0.72), 4, Paint()..color = accent);
    canvas.drawCircle(Offset(cx + w * 0.105, h * 0.72), 4, Paint()..color = accent);

    // 4. Torso / Futuristic Cyber Armour
    final torso = Path()
      ..moveTo(cx - w * 0.22, h * 0.31 + by)
      ..lineTo(cx + w * 0.22, h * 0.31 + by)
      ..lineTo(cx + w * 0.16, h * 0.61 + by * 0.4)
      ..lineTo(cx - w * 0.16, h * 0.61 + by * 0.4)
      ..close();
    canvas.drawPath(torso, armourPaint);
    canvas.drawPath(
      torso,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = accent.withValues(alpha: 0.55),
    );

    // Glowing Chest Core (arc-reactor style)
    final coreCenter = Offset(cx, h * 0.42 + by * 0.8);
    canvas.drawCircle(
      coreCenter,
      w * 0.068,
      Paint()
        ..shader = RadialGradient(
          colors: [const Color(0xFFD5FF63), accent, Colors.transparent],
        ).createShader(Rect.fromCircle(center: coreCenter, radius: w * 0.075)),
    );
    canvas.drawCircle(coreCenter, w * 0.032, Paint()..color = Colors.white);

    // 5. Shoulder Pauldrons
    for (final side in [-1.0, 1.0]) {
      final pauldron = Rect.fromCenter(
        center: Offset(cx + side * w * 0.24, h * 0.34 + by),
        width: w * 0.14,
        height: h * 0.11,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(pauldron, const Radius.circular(14)),
        armourPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(pauldron, const Radius.circular(14)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = accent.withValues(alpha: 0.7),
      );
    }

    // 6. Cyber Helmet + Glowing Visor
    final helmetRect = Rect.fromCenter(
      center: Offset(cx, h * 0.19 + by),
      width: w * 0.24,
      height: h * 0.19,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(helmetRect, const Radius.circular(24)),
      armourPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(helmetRect, const Radius.circular(24)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = const Color(0xFF00C8FF).withValues(alpha: 0.6),
    );
    // Visor
    final visor = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx + yaw * 14, h * 0.19 + by),
        width: w * 0.17,
        height: h * 0.045,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      visor,
      Paint()
        ..color = accent
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4),
    );

    // 7. Holographic Tactical Shield (right side)
    final scx = cx + w * 0.29 + yaw * 12;
    final scy = h * 0.49 + by * 0.6;
    final shield = Path()
      ..moveTo(scx, scy - h * 0.12)
      ..lineTo(scx + w * 0.12, scy - h * 0.06)
      ..lineTo(scx + w * 0.09, scy + h * 0.07)
      ..lineTo(scx, scy + h * 0.14)
      ..lineTo(scx - w * 0.09, scy + h * 0.07)
      ..lineTo(scx - w * 0.12, scy - h * 0.06)
      ..close();
    canvas.drawPath(shield, Paint()..color = accent.withValues(alpha: 0.18));
    canvas.drawPath(
      shield,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = accent,
    );
  }

  @override
  bool shouldRepaint(covariant _CyberGuardianPainter old) =>
      old.breathe != breathe || old.phase != phase || old.accent != accent || old.yaw != yaw;
}
