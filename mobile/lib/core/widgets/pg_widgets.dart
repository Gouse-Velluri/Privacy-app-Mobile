import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Staggered Enterprise Entrance Animation (fade + subtle upward glide)
class PgStaggerIn extends StatefulWidget {
  final Widget child;
  final int index;

  const PgStaggerIn({super.key, required this.child, this.index = 0});

  @override
  State<PgStaggerIn> createState() => _PgStaggerInState();
}

class _PgStaggerInState extends State<PgStaggerIn> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(_fade);
    final delay = Duration(milliseconds: (widget.index * 65).clamp(0, 390));
    Future.delayed(delay, () {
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
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Light Frosted Glassmorphism Card (Sky Blue + Royal Blue + Lemon Yellow)
class PgCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool selected;
  final VoidCallback? onTap;

  const PgCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.selected = false,
    this.onTap,
  });

  @override
  State<PgCard> createState() => _PgCardState();
}

class _PgCardState extends State<PgCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.radiusLg);
    return AnimatedScale(
      scale: _pressed && widget.onTap != null ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: (widget.selected ? AppColors.electricLavender : const Color(0xFF0EA5E9))
                  .withValues(alpha: widget.selected ? 0.18 : 0.10),
              blurRadius: 22,
              spreadRadius: -4,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: widget.selected
                      ? [
                          Colors.white.withValues(alpha: 0.90),
                          const Color(0xFFFEF9C3).withValues(alpha: 0.65),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.80),
                          const Color(0xFFE0F2FE).withValues(alpha: 0.58),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: radius,
                border: Border.all(
                  color: widget.selected
                      ? AppColors.electricLavender
                      : Colors.white.withValues(alpha: 0.92),
                  width: widget.selected ? 1.6 : 1.2,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: radius,
                  onHighlightChanged: (v) => setState(() => _pressed = v),
                  onTap: widget.onTap,
                  child: Padding(padding: widget.padding, child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PgPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  const PgPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        gradient: onPressed != null ? AppColors.lavenderGradient : null,
        color: onPressed == null ? AppColors.border : null,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        boxShadow: onPressed != null ? AppTheme.lavenderGlowShadow(opacity: 0.35) : null,
      ),
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
        ),
        child: loading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ],
              ),
      ),
    );
  }
}

class PgSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  const PgSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.72),
            foregroundColor: AppColors.electricLavender,
            side: const BorderSide(color: AppColors.borderVariant, width: 1.2),
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: AppColors.electricLavender),
                const SizedBox(width: 8),
              ],
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class PgBadge extends StatelessWidget {
  final String text;
  final Color color;

  const PgBadge({super.key, required this.text, this.color = AppColors.electricLavender});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// SHAP contribution bar that animates cleanly from 0 to its actual value
class PgShapBar extends StatelessWidget {
  final String label;
  final double shapValue;
  final double maxAbs;
  final String inputValue;
  final int index;

  const PgShapBar({
    super.key,
    required this.label,
    required this.shapValue,
    required this.maxAbs,
    required this.inputValue,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = shapValue >= 0;
    final barColor = isPositive ? AppColors.success : AppColors.error;
    final ratio = maxAbs > 0 ? (shapValue.abs() / maxAbs).clamp(0.05, 1.0) : 0.1;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(color: AppColors.primaryText, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '${shapValue >= 0 ? '+' : ''}${shapValue.toStringAsFixed(3)} (val: $inputValue)',
                style: TextStyle(color: barColor, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 5),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: ratio),
            duration: Duration(milliseconds: 450 + (index * 60).clamp(0, 420)),
            curve: Curves.easeOutCubic,
            builder: (context, val, _) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: val,
                minHeight: 8,
                backgroundColor: AppColors.secondaryBg,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Frosted Light Glass 5-Destination Bottom Navigation
class PgBottomNav extends StatelessWidget {
  final int currentIndex;
  const PgBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, Icons.home_rounded, 'Home', '/dashboard'),
      (Icons.assignment_outlined, Icons.assignment_rounded, 'Assess', '/assessment/intro'),
      (Icons.insights_outlined, Icons.insights_rounded, 'Insights', '/history'),
      (Icons.task_alt_outlined, Icons.task_alt_rounded, 'Actions', '/checklist'),
      (Icons.person_outline, Icons.person_rounded, 'Profile', '/profile'),
    ];

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.82),
            border: const Border(top: BorderSide(color: AppColors.border, width: 1)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 64,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(items.length, (i) {
                  final active = i == currentIndex;
                  final item = items[i];
                  return Expanded(
                    child: InkWell(
                      onTap: () {
                        if (!active) context.go(item.$4);
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedScale(
                            scale: active ? 1.15 : 1.0,
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOut,
                            child: Icon(
                              active ? item.$2 : item.$1,
                              color: active ? AppColors.electricLavender : AppColors.mutedSilver,
                              size: 23,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.$3,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                              color: active ? AppColors.electricLavender : AppColors.mutedSilver,
                            ),
                          ),
                          const SizedBox(height: 2),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: active ? 20 : 0,
                            height: 3,
                            decoration: BoxDecoration(
                              color: AppColors.lemonYellow,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
