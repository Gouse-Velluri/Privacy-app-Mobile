import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Scene 1: Deep-blue ocean waves with cyan/blue light reflections & subtle particles.
class OceanWavePainter extends CustomPainter {
  final double phase;
  const OceanWavePainter(this.phase);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF071426),
            Color(0xFF0B2545),
            Color(0xFF102A4C),
            Color(0xFF071426),
          ],
        ).createShader(rect),
    );

    final t = phase * 2 * math.pi;

    // Subtle yellow & cyan horizon glow
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.42),
      size.width * 0.48,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF38BDF8).withValues(alpha: 0.20),
            const Color(0xFFFACC15).withValues(alpha: 0.06),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.42),
          radius: size.width * 0.48,
        )),
    );

    // Two smooth layered ocean waves
    for (var wIdx = 0; wIdx < 2; wIdx++) {
      final baseY = size.height * (0.64 + wIdx * 0.08);
      final amp = 14.0 + wIdx * 6.0;
      final path = Path()..moveTo(0, baseY);
      for (double x = 0; x <= size.width; x += 12) {
        final y = baseY + math.sin((x / size.width) * 2.4 * math.pi + t + wIdx * 1.4) * amp;
        path.lineTo(x, y);
      }
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: wIdx == 0
                ? [const Color(0x4406B6D4), const Color(0x112563EB)]
                : [const Color(0x5538BDF8), const Color(0x220B2545)],
          ).createShader(rect),
      );
    }

    // Minimalist light particles
    for (var i = 0; i < 10; i++) {
      final px = (size.width * ((i * 0.13 + phase * 0.15) % 1.0));
      final py = size.height * (0.2 + (i % 5) * 0.12) + math.sin(t + i) * 8;
      canvas.drawCircle(
        Offset(px, py),
        i.isEven ? 2.0 : 1.3,
        Paint()
          ..color = (i % 3 == 0 ? const Color(0xFFFACC15) : const Color(0xFF38BDF8))
              .withValues(alpha: 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(covariant OceanWavePainter old) => old.phase != phase;
}

/// Scene 2 & 4: P (from left) + A (from right) collision -> PA Monogram + rotating protection ring.
class PaMonogramWidget extends StatelessWidget {
  final double collisionProgress; // 0..1
  final double ringRotation; // 0..1

  const PaMonogramWidget({
    super.key,
    required this.collisionProgress,
    required this.ringRotation,
  });

  @override
  Widget build(BuildContext context) {
    final t = Curves.easeOutCubic.transform(collisionProgress.clamp(0.0, 1.0));
    final offsetX = (1.0 - t) * 90.0;
    final burst = collisionProgress > 0.72
        ? ((1.0 - ((collisionProgress - 0.72) / 0.28)).clamp(0.0, 1.0))
        : 0.0;

    return SizedBox(
      width: 156,
      height: 156,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Rotating subtle protection ring
          Transform.rotate(
            angle: ringRotation * 2 * math.pi,
            child: Container(
              width: 142,
              height: 142,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.45),
                  width: 1.6,
                ),
                gradient: SweepGradient(
                  colors: [
                    Colors.transparent,
                    const Color(0xFF38BDF8).withValues(alpha: 0.55),
                    const Color(0xFFFACC15).withValues(alpha: 0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Collision ripple burst
          if (burst > 0)
            Container(
              width: 96 + (1 - burst) * 70,
              height: 96 + (1 - burst) * 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF38BDF8).withValues(alpha: burst * 0.7),
                  width: 2.2,
                ),
              ),
            ),

          // Glass badge housing the PA monogram
          Container(
            width: 108,
            height: 108,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.55), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.38),
                  blurRadius: 24,
                ),
              ],
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.translate(
                    offset: Offset(-offsetX, 0),
                    child: const Text(
                      'P',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2,
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(offsetX, 0),
                    child: const Text(
                      'A',
                      style: TextStyle(
                        color: Color(0xFFFACC15),
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
