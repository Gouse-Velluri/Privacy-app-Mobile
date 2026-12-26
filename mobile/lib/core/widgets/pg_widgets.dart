import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Staggered Entrance Animation (fade + subtle upward glide)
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
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(_fade);
    final delay = Duration(milliseconds: (widget.index * 55).clamp(0, 330));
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

/// Primary Glassmorphism Card (Dark Cybersecurity / Light Glass adaptive)
class PremiumGlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool selected;
  final Color? glowColor;
  final VoidCallback? onTap;

  const PremiumGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.selected = false,
    this.glowColor,
    this.onTap,
  });

  @override
  State<PremiumGlassCard> createState() => _PremiumGlassCardState();
}

class _PremiumGlassCardState extends State<PremiumGlassCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppTheme.radiusLg);
    final accent = widget.glowColor ?? AppColors.electricEmerald;

    return AnimatedScale(
      scale: _pressed && widget.onTap != null ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: (widget.selected ? accent : (isDark ? Colors.black : AppColors.electricPurple))
                  .withValues(alpha: widget.selected ? 0.24 : (isDark ? 0.35 : 0.08)),
              blurRadius: widget.selected ? 22 : 16,
              spreadRadius: -4,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? (widget.selected
                          ? [
                              AppColors.surfaceElevated.withValues(alpha: 0.92),
                              accent.withValues(alpha: 0.14),
                            ]
                          : [
                              AppColors.darkCharcoal.withValues(alpha: 0.86),
                              AppColors.deepBlack.withValues(alpha: 0.78),
                            ])
                      : (widget.selected
                          ? [Colors.white.withValues(alpha: 0.96), accent.withValues(alpha: 0.10)]
                          : [Colors.white.withValues(alpha: 0.88), const Color(0xFFF1F5F9).withValues(alpha: 0.80)]),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: radius,
                border: Border.all(
                  color: widget.selected
                      ? accent
                      : (isDark ? Colors.white.withValues(alpha: 0.10) : AppColors.lightBorder),
                  width: widget.selected ? 1.6 : 1.0,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: radius,
                  onHighlightChanged: (v) {
                    if (mounted) setState(() => _pressed = v);
                  },
                  onTap: widget.onTap == null
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          widget.onTap!();
                        },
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

/// Backward-compatible alias
class PgCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return PremiumGlassCard(
      padding: padding,
      selected: selected,
      onTap: onTap,
      child: child,
    );
  }
}

class AnimatedGradientButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final Gradient? gradient;

  const AnimatedGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.gradient,
  });

  @override
  State<AnimatedGradientButton> createState() => _AnimatedGradientButtonState();
}

class _AnimatedGradientButtonState extends State<AnimatedGradientButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.loading;
    return AnimatedScale(
      scale: _pressed && enabled ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          gradient: widget.onPressed != null
              ? (widget.gradient ?? AppColors.emeraldLimeGradient)
              : null,
          color: widget.onPressed == null ? AppColors.darkCharcoal : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          boxShadow: widget.onPressed != null
              ? AppTheme.emeraldGlowShadow(opacity: _pressed ? 0.45 : 0.28)
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            onHighlightChanged: (v) {
              if (mounted) setState(() => _pressed = v);
            },
            onTap: enabled
                ? () {
                    HapticFeedback.mediumImpact();
                    widget.onPressed!();
                  }
                : null,
            child: SizedBox(
              height: 52,
              width: double.infinity,
              child: Center(
                child: widget.loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.deepBlack,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(widget.icon, size: 18, color: AppColors.deepBlack),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            widget.label,
                            style: const TextStyle(
                              color: AppColors.deepBlack,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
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
    return AnimatedGradientButton(
      label: label,
      onPressed: onPressed,
      loading: loading,
      icon: icon,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: OutlinedButton(
          onPressed: onPressed == null
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  onPressed!();
                },
          style: OutlinedButton.styleFrom(
            backgroundColor: isDark
                ? AppColors.darkCharcoal.withValues(alpha: 0.72)
                : Colors.white.withValues(alpha: 0.85),
            foregroundColor: AppColors.electricEmerald,
            side: BorderSide(
              color: AppColors.electricEmerald.withValues(alpha: 0.45),
              width: 1.2,
            ),
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: AppColors.electricEmerald),
                const SizedBox(width: 8),
              ],
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class NeonIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;
  final String? tooltip;

  const NeonIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.color = AppColors.electricEmerald,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final btn = InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        HapticFeedback.selectionClick();
        onPressed();
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: btn) : btn;
  }
}

class PgBadge extends StatelessWidget {
  final String text;
  final Color color;

  const PgBadge({super.key, required this.text, this.color = AppColors.electricEmerald});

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

class AnimatedNotificationBadge extends StatelessWidget {
  final int count;
  final Widget child;

  const AnimatedNotificationBadge({super.key, required this.count, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (count > 0)
          Positioned(
            right: -3,
            top: -3,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.7, end: 1.0),
              duration: const Duration(milliseconds: 350),
              curve: Curves.elasticOut,
              builder: (_, s, c) => Transform.scale(scale: s, child: c),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: AppColors.neonLime,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(color: AppColors.neonLime.withValues(alpha: 0.55), blurRadius: 8),
                  ],
                ),
                child: Text(
                  count > 9 ? '9+' : '$count',
                  style: const TextStyle(
                    color: AppColors.deepBlack,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class CircularProgressWidget extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color color;
  final Widget? center;

  const CircularProgressWidget({
    super.key,
    required this.progress,
    this.size = 76,
    this.strokeWidth = 7,
    this.color = AppColors.electricEmerald,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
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
                painter: _RingPainter(progress: val, strokeWidth: strokeWidth, color: color),
              ),
              if (center != null) center!,
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color color;
  _RingPainter({required this.progress, required this.strokeWidth, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..shader = SweepGradient(
          colors: [color, AppColors.neonLime, AppColors.electricPurple, color],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress || old.color != color;
}

/// Backward-compatible alias for CircularProgressWidget.
class AnimatedProgressRing extends StatelessWidget {
  final double progress;
  final double size;
  final Color color;
  final String? centerLabel;

  const AnimatedProgressRing({
    super.key,
    required this.progress,
    this.size = 90,
    this.color = AppColors.electricEmerald,
    this.centerLabel,
  });

  @override
  Widget build(BuildContext context) {
    return CircularProgressWidget(
      progress: progress,
      size: size,
      color: color,
      center: centerLabel != null
          ? Text(
              centerLabel!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.2,
              ),
            )
          : null,
    );
  }
}

class AnimatedScoreCard extends StatelessWidget {
  final String title;
  final double score; // 0..100
  final String subtitle;
  final Color accent;
  final VoidCallback? onTap;

  const AnimatedScoreCard({
    super.key,
    required this.title,
    required this.score,
    required this.subtitle,
    this.accent = AppColors.electricEmerald,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumGlassCard(
      glowColor: accent,
      onTap: onTap,
      child: Row(
        children: [
          CircularProgressWidget(
            progress: (score / 100).clamp(0.0, 1.0),
            size: 74,
            color: accent,
            center: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: score),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Text(
                '${v.round()}%',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedStatCard extends StatelessWidget {
  final String label;
  final int value;
  final String suffix;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const AnimatedStatCard({
    super.key,
    required this.label,
    required this.value,
    this.suffix = '',
    required this.icon,
    this.color = AppColors.electricEmerald,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumGlassCard(
      glowColor: color,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: value),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => Text(
              '$v$suffix',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12)),
        ],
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
    final barColor = isPositive ? AppColors.electricEmerald : AppColors.error;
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
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${shapValue >= 0 ? '+' : ''}${shapValue.toStringAsFixed(3)} (val: $inputValue)',
                style: TextStyle(color: barColor, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: ratio),
            duration: Duration(milliseconds: 450 + (index * 60).clamp(0, 420)),
            curve: Curves.easeOutCubic,
            builder: (context, val, _) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: val,
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SHAPFeatureCard extends StatefulWidget {
  final String label;
  final double shapValue;
  final double maxAbs;
  final String inputValue;
  final String? explanation;
  final int index;

  const SHAPFeatureCard({
    super.key,
    required this.label,
    required this.shapValue,
    required this.maxAbs,
    required this.inputValue,
    this.explanation,
    this.index = 0,
  });

  @override
  State<SHAPFeatureCard> createState() => _SHAPFeatureCardState();
}

class _SHAPFeatureCardState extends State<SHAPFeatureCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final isPositive = widget.shapValue >= 0;
    return PremiumGlassCard(
      padding: const EdgeInsets.all(14),
      glowColor: isPositive ? AppColors.electricEmerald : AppColors.error,
      onTap: () => setState(() => _expanded = !_expanded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PgShapBar(
            label: widget.label,
            shapValue: widget.shapValue,
            maxAbs: widget.maxAbs,
            inputValue: widget.inputValue,
            index: widget.index,
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                widget.explanation ??
                    'Model contribution: ${isPositive ? "pushes toward Protective" : "pushes toward Non-Protective"} behavior (describes model behavior, not causality).',
                style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12),
              ),
            ),
            crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}

class PremiumChartCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget chart;
  final Widget? trailing;

  const PremiumChartCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.chart,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12)),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 16),
          chart,
        ],
      ),
    );
  }
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBack;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBack = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
      leading: showBack && Navigator.of(context).canPop()
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              onPressed: () {
                HapticFeedback.selectionClick();
                Navigator.of(context).pop();
              },
            )
          : null,
      actions: actions,
    );
  }
}

class SkeletonLoadingCard extends StatelessWidget {
  final double height;
  const SkeletonLoadingCard({super.key, this.height = 100});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.darkCharcoal : const Color(0xFFE2E8F0),
      highlightColor: isDark ? AppColors.surfaceElevated : Colors.white,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCharcoal : Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        ),
      ),
    );
  }
}

class InteractiveSelectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const InteractiveSelectionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumGlassCard(
      selected: selected,
      glowColor: AppColors.electricEmerald,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: selected ? AppColors.electricEmerald : AppColors.mutedSilver,
              size: 20,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12)),
                ],
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? AppColors.electricEmerald : Colors.transparent,
              border: Border.all(
                color: selected ? AppColors.electricEmerald : AppColors.mutedSilver,
                width: 1.8,
              ),
            ),
            child: selected
                ? const Icon(Icons.check, size: 14, color: AppColors.deepBlack)
                : null,
          ),
        ],
      ),
    );
  }
}

class PremiumBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkCharcoal.withValues(alpha: 0.94)
                  : Colors.white.withValues(alpha: 0.95),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
              border: Border.all(color: AppColors.electricEmerald.withValues(alpha: 0.25)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.mutedSilver.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 5-Destination Bottom Navigation: Home | Assessment | AI Insights | History | Profile
class AnimatedBottomNavigation extends StatelessWidget {
  final int currentIndex;
  const AnimatedBottomNavigation({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const routes = [
      '/dashboard',
      '/assessment/intro',
      '/analytics',
      '/history',
      '/profile',
    ];
    const items = [
      (Icons.home_rounded, 'Home'),
      (Icons.assignment_turned_in_rounded, 'Assess'),
      (Icons.auto_graph_rounded, 'Insights'),
      (Icons.history_rounded, 'History'),
      (Icons.person_rounded, 'Profile'),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkCharcoal.withValues(alpha: 0.88)
                  : Colors.white.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: isDark
                    ? AppColors.electricEmerald.withValues(alpha: 0.25)
                    : AppColors.lightBorder,
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(items.length, (i) {
                final active = i == currentIndex;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (!active) {
                        HapticFeedback.selectionClick();
                        context.go(routes[i]);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        gradient: active ? AppColors.emeraldLimeGradient : null,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedScale(
                            scale: active ? 1.12 : 1.0,
                            duration: const Duration(milliseconds: 180),
                            child: Icon(
                              items[i].$1,
                              size: 20,
                              color: active ? AppColors.deepBlack : AppColors.mutedSilver,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            items[i].$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                              color: active ? AppColors.deepBlack : AppColors.mutedSilver,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

/// Backward-compatible alias
class PgBottomNav extends StatelessWidget {
  final int currentIndex;
  const PgBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return AnimatedBottomNavigation(currentIndex: currentIndex);
  }
}
