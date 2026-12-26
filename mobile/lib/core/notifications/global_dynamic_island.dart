import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import 'live_notification_service.dart';

/// Persistent in-app Dynamic Island pill available across all screens from startup.
class GlobalDynamicIslandOverlay extends ConsumerWidget {
  const GlobalDynamicIslandOverlay({super.key});

  (IconData, Color) _visual(LiveEventType type) {
    switch (type) {
      case LiveEventType.init:
        return (Icons.shield_rounded, const Color(0xFFD7E9FA));
      case LiveEventType.authSuccess:
        return (Icons.verified_user_rounded, AppColors.privacyGreen);
      case LiveEventType.authError:
      case LiveEventType.privacyRisk:
        return (Icons.warning_amber_rounded, AppColors.privacyAmber);
      case LiveEventType.camera:
        return (Icons.camera_alt_rounded, AppColors.privacyGreen);
      case LiveEventType.microphone:
        return (Icons.mic_rounded, const Color(0xFFD7E9FA));
      case LiveEventType.location:
        return (Icons.my_location_rounded, AppColors.privacyGreen);
      case LiveEventType.aiScanning:
        return (Icons.water_drop_rounded, const Color(0xFFD7E9FA));
      case LiveEventType.aiComplete:
        return (Icons.check_circle_rounded, AppColors.privacyGreen);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(liveNotificationProvider);
    final expanded = live.islandExpanded;
    final (icon, accent) = _visual(live.currentType);

    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          ref.read(liveNotificationProvider.notifier).toggleExpanded();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 580),
          curve: Curves.easeOutBack,
          width: expanded ? 320 : 154,
          height: expanded ? 72 : 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF17191E).withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(38),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.28),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: expanded
                ? Row(
                    key: const ValueKey('island_expanded'),
                    children: [
                      Icon(icon, color: accent, size: 22),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              live.status,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              live.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.water_drop_outlined,
                        color: Color(0xFFD7E9FA),
                        size: 16,
                      ),
                    ],
                  )
                : Row(
                    key: const ValueKey('island_compact'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: accent, size: 14),
                      const SizedBox(width: 7),
                      const Flexible(
                        child: Text(
                          'PRIVACY AI',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 10.5,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
