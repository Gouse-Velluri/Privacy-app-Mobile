import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import 'liquid_water_effects.dart';

/// Multi-layered Apple-inspired Liquid Glass surface with realistic specular
/// top-left highlight edge, soft translucent tint, and natural depth shadow.
class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blurSigma;
  final Color? tintColor;
  final bool elevated;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 28,
    this.blurSigma = 18,
    this.tintColor,
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);
    final baseTint = tintColor ?? (isDark ? Colors.white : Colors.white);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.08),
                  blurRadius: 28,
                  spreadRadius: -6,
                  offset: const Offset(0, 14),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        baseTint.withValues(alpha: 0.14),
                        baseTint.withValues(alpha: 0.06),
                        baseTint.withValues(alpha: 0.03),
                      ]
                    : [
                        baseTint.withValues(alpha: 0.78),
                        baseTint.withValues(alpha: 0.56),
                        AppColors.softBlue.withValues(alpha: 0.32),
                      ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: isDark ? 0.24 : 0.78),
                width: 1.0,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Transparent frosted-glass input field with matching glass icon housing.
class LiquidGlassTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;

  const LiquidGlassTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: isDark
                ? Colors.white.withValues(alpha: 0.07)
                : Colors.white.withValues(alpha: 0.65),
            border: Border.all(
              color: Colors.white.withValues(alpha: isDark ? 0.20 : 0.85),
              width: 0.9,
            ),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: TextStyle(
              color: isDark ? AppColors.pureWhite : AppColors.deepCharcoal,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(
                color: isDark ? AppColors.mistGrey : AppColors.lightMutedText,
                fontSize: 13.5,
              ),
              prefixIcon: Icon(
                icon,
                size: 19,
                color: isDark ? Colors.white.withValues(alpha: 0.72) : AppColors.graphite,
              ),
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fluid liquid-glass pill button with tactile elastic press deformation.
class LiquidGlassButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final bool primary;

  const LiquidGlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.primary = true,
  });

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = widget.onPressed != null && !widget.loading;

    return AnimatedScale(
      scale: _pressed && enabled ? 0.968 : 1.0,
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOutCubic,
      child: WaterRippleTap(
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed!();
              }
            : null,
        child: GestureDetector(
          onTapDown: (_) {
            if (enabled && mounted) setState(() => _pressed = true);
          },
          onTapUp: (_) {
            if (mounted) setState(() => _pressed = false);
          },
          onTapCancel: () {
            if (mounted) setState(() => _pressed = false);
          },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 54,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            gradient: widget.primary
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            Colors.white.withValues(alpha: _pressed ? 0.92 : 0.86),
                            AppColors.softBlue.withValues(alpha: 0.78),
                          ]
                        : [
                            AppColors.deepCharcoal,
                            AppColors.graphite,
                          ],
                  )
                : LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: isDark ? 0.14 : 0.65),
                      Colors.white.withValues(alpha: isDark ? 0.06 : 0.45),
                    ],
                  ),
            border: Border.all(
              color: Colors.white.withValues(alpha: isDark ? 0.42 : 0.85),
              width: 1.0,
            ),
            boxShadow: widget.primary
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.14),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: widget.loading
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: widget.primary
                          ? (isDark ? AppColors.deepCharcoal : Colors.white)
                          : (isDark ? Colors.white : AppColors.deepCharcoal),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          size: 18,
                          color: widget.primary
                              ? (isDark ? AppColors.deepCharcoal : Colors.white)
                              : (isDark ? Colors.white : AppColors.deepCharcoal),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                          color: widget.primary
                              ? (isDark ? AppColors.deepCharcoal : Colors.white)
                              : (isDark ? Colors.white : AppColors.deepCharcoal),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
        ),
    );
  }
}

/// Circular translucent glass icon badge matching the Liquid Glass system.
class LiquidGlassIconBadge extends StatelessWidget {
  final IconData icon;
  final double size;

  const LiquidGlassIconBadge({super.key, required this.icon, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.72),
            border: Border.all(
              color: Colors.white.withValues(alpha: isDark ? 0.28 : 0.90),
              width: 1.0,
            ),
          ),
          child: Icon(
            icon,
            size: size * 0.46,
            color: isDark ? Colors.white : AppColors.deepCharcoal,
          ),
        ),
      ),
    );
  }
}
