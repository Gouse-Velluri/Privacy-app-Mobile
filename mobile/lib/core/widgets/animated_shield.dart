import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// 3D Metallic Silver Shield with Electric Lavender Neural Network & Sheen
class AnimatedShield extends StatefulWidget {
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
  State<AnimatedShield> createState() => _AnimatedShieldState();
}

class _AnimatedShieldState extends State<AnimatedShield> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.pulseFast ? 1400 : 2800),
    );
    if (widget.animate) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant AnimatedShield oldWidget) {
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
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = widget.animate ? _ctrl.value : 0.35;
          final dy = widget.animate ? math.sin(t * 2 * math.pi) * 5.0 : 0.0;
          return Transform.translate(
            offset: Offset(0, dy),
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _ShieldPainter(progress: t),
            ),
          );
        },
      ),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  final double progress;
  _ShieldPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // 1. Electric Lavender ambient aura
    final pulse = 0.5 + 0.5 * math.sin(progress * 2 * math.pi);
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.electricLavender.withValues(alpha: 0.30 + 0.16 * pulse),
          AppColors.electricLavender.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: w * 0.52));
    canvas.drawCircle(Offset(cx, cy), w * 0.52, auraPaint);

    // 2. Shield path
    final shield = Path()
      ..moveTo(cx, h * 0.08)
      ..lineTo(w * 0.86, h * 0.22)
      ..cubicTo(w * 0.86, h * 0.58, w * 0.72, h * 0.80, cx, h * 0.93)
      ..cubicTo(w * 0.28, h * 0.80, w * 0.14, h * 0.58, w * 0.14, h * 0.22)
      ..close();

    // Dark 3D interior
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF1F1F29), Color(0xFF0A0A0F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(shield, bodyPaint);

    // Metallic silver rim
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.038
      ..shader = LinearGradient(
        colors: const [
          AppColors.lightSilver,
          AppColors.metallicSilver,
          Color(0xFF6B6B76),
          AppColors.lightSilver,
        ],
        stops: [0.0, (progress * 0.6 + 0.2).clamp(0.1, 0.8), 0.85, 1.0],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(shield, rimPaint);

    // 3. Neural network nodes & animated connections
    final nodes = [
      Offset(cx, h * 0.34),
      Offset(cx - w * 0.15, h * 0.48),
      Offset(cx + w * 0.15, h * 0.48),
      Offset(cx, h * 0.55),
      Offset(cx - w * 0.13, h * 0.68),
      Offset(cx + w * 0.13, h * 0.68),
      Offset(cx, h * 0.76),
    ];
    final edges = [
      [0, 1], [0, 2], [0, 3], [1, 3], [2, 3], [1, 4], [2, 5], [3, 4], [3, 5], [4, 6], [5, 6]
    ];

    final linePaint = Paint()
      ..color = AppColors.electricLavender.withValues(alpha: 0.55 + 0.35 * pulse)
      ..strokeWidth = w * 0.016
      ..strokeCap = StrokeCap.round;

    for (final e in edges) {
      canvas.drawLine(nodes[e[0]], nodes[e[1]], linePaint);
    }

    for (int i = 0; i < nodes.length; i++) {
      final nodeWave = 0.5 + 0.5 * math.sin(progress * 2 * math.pi - i * 0.7);
      final nodePaint = Paint()
        ..color = Color.lerp(AppColors.electricLavender, AppColors.lightLavender, nodeWave)!;
      canvas.drawCircle(nodes[i], w * (0.028 + 0.008 * nodeWave), nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ShieldPainter oldDelegate) => oldDelegate.progress != progress;
}

/// Splash Screen Animated Sequence
class AnimatedSplashLogo extends StatefulWidget {
  final bool reducedMotion;
  const AnimatedSplashLogo({super.key, this.reducedMotion = false});

  @override
  State<AnimatedSplashLogo> createState() => _AnimatedSplashLogoState();
}

class _AnimatedSplashLogoState extends State<AnimatedSplashLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _introCtrl;

  @override
  void initState() {
    super.initState();
    _introCtrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.reducedMotion ? 200 : 1100),
    )..forward();
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = CurvedAnimation(parent: _introCtrl, curve: Curves.easeOutBack);
    final fade = CurvedAnimation(parent: _introCtrl, curve: Curves.easeOut);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: Tween<double>(begin: 0.78, end: 1.0).animate(scale),
          child: FadeTransition(
            opacity: fade,
            child: AnimatedHeroLogo(size: 168, animate: !widget.reducedMotion),
          ),
        ),
        const SizedBox(height: 18),
        FadeTransition(
          opacity: fade,
          child: const Text(
            'PrivacyGuard AI',
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
        ),
        const SizedBox(height: 6),
        FadeTransition(
          opacity: fade,
          child: const Text(
            'Understand Your Privacy. Take Control.',
            style: TextStyle(color: AppColors.metallicSilver, fontSize: 14),
          ),
        ),
      ],
    );
  }
}

/// Floating, breathing animation wrapper around the uploaded PrivacyGuard Hero Logo
class AnimatedHeroLogo extends StatefulWidget {
  final double size;
  final bool animate;

  const AnimatedHeroLogo({super.key, this.size = 160, this.animate = true});

  @override
  State<AnimatedHeroLogo> createState() => _AnimatedHeroLogoState();
}

class _AnimatedHeroLogoState extends State<AnimatedHeroLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
    if (widget.animate) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant AnimatedHeroLogo oldWidget) {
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
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          final t = widget.animate ? _ctrl.value : 0.25;
          final dy = widget.animate ? math.sin(t * 2 * math.pi) * 6.0 : 0.0;
          final pulse = 0.5 + 0.5 * math.sin(t * 2 * math.pi);
          return Transform.translate(
            offset: Offset(0, dy),
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.electricLavender.withValues(alpha: 0.20 + 0.16 * pulse),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: ClipOval(
          child: Image.asset(
            'assets/images/privacyguard_hero.png',
            width: widget.size,
            height: widget.size,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

/// Brand intro header widget
class BrandIntroAnimation extends StatelessWidget {
  final bool reducedMotion;
  const BrandIntroAnimation({super.key, this.reducedMotion = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedShield(size: 40, animate: !reducedMotion),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('PrivacyGuard AI', style: TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.w700, fontSize: 16)),
            Text('Explainable Privacy Engine', style: TextStyle(color: AppColors.lightLavender, fontSize: 11)),
          ],
        ),
      ],
    );
  }
}

/// Loading Shield for AI Prediction Processing
class LoadingShield extends StatelessWidget {
  final bool reducedMotion;
  const LoadingShield({super.key, this.reducedMotion = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedShield(size: 120, animate: !reducedMotion, pulseFast: true);
  }
}

/// Smooth Animated Circular Progress Ring
class AnimatedProgressRing extends StatelessWidget {
  final double progress;
  final double size;
  final Color color;
  final String centerLabel;

  const AnimatedProgressRing({
    super.key,
    required this.progress,
    this.size = 92,
    this.color = AppColors.electricLavender,
    required this.centerLabel,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, val, _) {
          return SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size.square(size),
                  painter: _RingPainter(progress: val, color: color),
                ),
                Text(
                  centerLabel,
                  style: const TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 6;
    final bg = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7;
    canvas.drawCircle(center, radius, bg);

    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
