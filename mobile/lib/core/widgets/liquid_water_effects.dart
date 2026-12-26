import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Realistic translucent water-droplet logo painter with curved specular highlight.
class WaterDropPainter extends CustomPainter {
  final double progress;
  const WaterDropPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = Offset(size.width / 2, size.height / 2);
    final pulse = 0.96 + 0.04 * math.sin(progress * 2 * math.pi);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(pulse);
    canvas.translate(-center.dx, -center.dy);

    final path = Path()
      ..moveTo(center.dx, size.height * 0.08)
      ..cubicTo(
        size.width * 0.83,
        size.height * 0.42,
        size.width * 0.85,
        size.height * 0.76,
        center.dx,
        size.height * 0.91,
      )
      ..cubicTo(
        size.width * 0.15,
        size.height * 0.76,
        size.width * 0.17,
        size.height * 0.42,
        center.dx,
        size.height * 0.08,
      )
      ..close();

    canvas.drawShadow(path, const Color(0xFF8FAFCF), 18, true);

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFDDEBFA),
          Color(0xFFAFCBE6),
          Color(0xFFF9FCFF),
        ],
      ).createShader(rect);
    canvas.drawPath(path, fillPaint);

    // Subtle glass rim
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: 0.92),
    );

    // Specular water highlight
    final shine = Path()
      ..moveTo(size.width * 0.37, size.height * 0.30)
      ..quadraticBezierTo(
        size.width * 0.27,
        size.height * 0.51,
        size.width * 0.43,
        size.height * 0.66,
      );
    canvas.drawPath(
      shine,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.88)
        ..strokeWidth = 3.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant WaterDropPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class AnimatedWaterDrop extends StatefulWidget {
  final double size;
  const AnimatedWaterDrop({super.key, this.size = 150});

  @override
  State<AnimatedWaterDrop> createState() => _AnimatedWaterDropState();
}

class _AnimatedWaterDropState extends State<AnimatedWaterDrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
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
        builder: (_, __) {
          final dy = math.sin(_ctrl.value * 2 * math.pi) * 4.5;
          return Transform.translate(
            offset: Offset(0, dy),
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: WaterDropPainter(_ctrl.value),
            ),
          );
        },
      ),
    );
  }
}

/// Pure Liquid-Water Ambient Background Painter (Light default + Dark mode adaptive).
class LiquidBackgroundPainter extends CustomPainter {
  final double animation;
  final bool isDark;

  const LiquidBackgroundPainter(this.animation, {this.isDark = false});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF17191E), Color(0xFF1D2129), Color(0xFF15181E)]
            : const [Color(0xFFFFFFFF), Color(0xFFF7F8FA), Color(0xFFEAF2FA), Color(0xFFFFFFFF)],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    final waveShift = math.sin(animation * 2 * math.pi) * size.height * 0.035;
    final wave = Path()
      ..moveTo(0, size.height * 0.72 + waveShift)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.59 - waveShift,
        size.width * 0.70,
        size.height * 0.87 + waveShift,
        size.width,
        size.height * 0.69 - waveShift * 0.5,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      wave,
      Paint()
        ..shader = LinearGradient(
          colors: isDark
              ? const [Color(0x186B8FB8), Color(0x22343840), Color(0x0AFFFFFF)]
              : const [Color(0x22A9C8E8), Color(0x44DCEBFA), Color(0x14EAE4F6)],
        ).createShader(rect),
    );

    final orbCenter = Offset(
      size.width * 0.82,
      size.height * (0.28 + 0.05 * math.cos(animation * 2 * math.pi)),
    );
    canvas.drawCircle(
      orbCenter,
      size.width * 0.52,
      Paint()
        ..shader = RadialGradient(
          colors: [
            (isDark ? const Color(0xFF4A5365) : const Color(0xFFD8E9F8))
                .withValues(alpha: isDark ? 0.22 : 0.42),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: orbCenter, radius: size.width * 0.52)),
    );
  }

  @override
  bool shouldRepaint(covariant LiquidBackgroundPainter oldDelegate) =>
      oldDelegate.animation != animation || oldDelegate.isDark != isDark;
}

/// Touch-position expanding water ripple overlay for fluid interactive surfaces.
class WaterRippleTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const WaterRippleTap({super.key, required this.child, this.onTap});

  @override
  State<WaterRippleTap> createState() => _WaterRippleTapState();
}

class _WaterRippleTapState extends State<WaterRippleTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rippleCtrl;
  Offset? _tapPos;

  @override
  void initState() {
    super.initState();
    _rippleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _rippleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (d) {
        setState(() => _tapPos = d.localPosition);
        _rippleCtrl.forward(from: 0);
      },
      onTap: widget.onTap,
      child: Stack(
        children: [
          widget.child,
          if (_tapPos != null)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _rippleCtrl,
                  builder: (_, __) {
                    if (!_rippleCtrl.isAnimating && _rippleCtrl.value == 0) {
                      return const SizedBox.shrink();
                    }
                    return CustomPaint(
                      painter: _RipplePainter(
                        center: _tapPos!,
                        progress: _rippleCtrl.value,
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  final Offset center;
  final double progress;
  _RipplePainter({required this.center, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final maxR = math.max(size.width, size.height) * 0.75;
    final r = maxR * Curves.easeOutCubic.transform(progress);
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * (1 - progress)
        ..color = const Color(0xFF9BBBD9).withValues(alpha: (1 - progress) * 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant _RipplePainter old) =>
      old.progress != progress || old.center != center;
}
