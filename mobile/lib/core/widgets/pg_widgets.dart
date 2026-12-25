import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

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
    return AnimatedScale(
      scale: _pressed && widget.onTap != null ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          gradient: widget.selected ? null : AppColors.darkSurfaceGradient,
          color: widget.selected ? AppColors.elevatedCard : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: widget.selected ? AppColors.electricLavender : AppColors.border,
            width: widget.selected ? 1.5 : 1.0,
          ),
          boxShadow: widget.selected ? AppTheme.lavenderGlowShadow(opacity: 0.25) : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            onHighlightChanged: (v) => setState(() => _pressed = v),
            onTap: widget.onTap,
            child: Padding(padding: widget.padding, child: widget.child),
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
                  Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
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
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.primaryBg,
        foregroundColor: AppColors.metallicSilver,
        side: const BorderSide(color: AppColors.metallicSilver, width: 1),
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: AppColors.metallicSilver),
            const SizedBox(width: 8),
          ],
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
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
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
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
                  style: const TextStyle(color: AppColors.lightSilver, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                '${shapValue >= 0 ? '+' : ''}${shapValue.toStringAsFixed(3)} (val: $inputValue)',
                style: TextStyle(color: barColor, fontSize: 12, fontWeight: FontWeight.w600),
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

/// 5-Destination Premium Bottom Navigation: Home, Assess, Insights, Actions, Profile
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

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.secondaryBg,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.8)),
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
                          color: active ? AppColors.electricLavender : AppColors.metallicSilver,
                          size: 23,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.$3,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                          color: active ? AppColors.lightLavender : AppColors.mutedSilver,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: active ? 18 : 0,
                        height: 2.5,
                        decoration: BoxDecoration(
                          color: AppColors.electricLavender,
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
    );
  }
}
