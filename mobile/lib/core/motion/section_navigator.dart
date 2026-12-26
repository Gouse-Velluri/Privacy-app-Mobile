import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../widgets/ocean_intro_painter.dart';

/// Coordinates section-to-section navigation with a 1-second Privacy AI (PA)
/// loading overlay, duplicate-tap protection, and smooth fade reveal.
class SectionNavigator {
  SectionNavigator._();

  static bool _isNavigating = false;

  static Future<void> navigate(
    BuildContext context, {
    required String route,
    required String loadingLabel,
    bool push = false,
  }) async {
    if (_isNavigating) return;
    _isNavigating = true;
    HapticFeedback.selectionClick();

    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final overlayState = Overlay.maybeOf(context, rootOverlay: true);

    if (overlayState == null || reduced) {
      try {
        if (context.mounted) {
          if (push) {
            context.push(route);
          } else {
            context.go(route);
          }
        }
      } finally {
        _isNavigating = false;
      }
      return;
    }

    final entry = OverlayEntry(
      builder: (_) => _SectionLoadingOverlay(label: loadingLabel),
    );
    overlayState.insert(entry);

    try {
      await Future.delayed(const Duration(milliseconds: 950));
      if (context.mounted) {
        if (push) {
          context.push(route);
        } else {
          context.go(route);
        }
      }
      await Future.delayed(const Duration(milliseconds: 140));
    } finally {
      entry.remove();
      _isNavigating = false;
    }
  }
}

class _SectionLoadingOverlay extends StatefulWidget {
  final String label;
  const _SectionLoadingOverlay({required this.label});

  @override
  State<_SectionLoadingOverlay> createState() => _SectionLoadingOverlayState();
}

class _SectionLoadingOverlayState extends State<_SectionLoadingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: (isDark ? const Color(0xFF071426) : const Color(0xFFF8FAFC))
          .withValues(alpha: 0.94),
      child: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) {
            final fade = Curves.easeOutCubic.transform((_ctrl.value * 2.2).clamp(0.0, 1.0));
            return Opacity(
              opacity: fade,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PaMonogramWidget(
                    collisionProgress: (_ctrl.value * 1.4).clamp(0.4, 1.0),
                    ringRotation: _ctrl.value,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0B2545),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: 140,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: _ctrl.value,
                        minHeight: 3.5,
                        backgroundColor: (isDark ? Colors.white : const Color(0xFF2563EB))
                            .withValues(alpha: 0.14),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
