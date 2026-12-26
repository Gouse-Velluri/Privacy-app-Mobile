import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../features/device_privacy/permission_state.dart';
import '../theme/app_colors.dart';
import 'live_notification_service.dart';

/// Persistent in-app Dynamic Island capsule aligned with centred punch-hole
/// cutouts (such as OnePlus 13R) using MediaQuery displayFeatures & padding.
class GlobalDynamicIslandOverlay extends ConsumerWidget {
  const GlobalDynamicIslandOverlay({super.key});

  (IconData, Color) _visual(LiveEventType type) {
    switch (type) {
      case LiveEventType.init:
        return (Icons.shield_rounded, const Color(0xFF38BDF8));
      case LiveEventType.authSuccess:
        return (Icons.verified_user_rounded, AppColors.privacyGreen);
      case LiveEventType.authError:
      case LiveEventType.privacyRisk:
        return (Icons.warning_amber_rounded, AppColors.accentYellow);
      case LiveEventType.camera:
        return (Icons.camera_alt_rounded, AppColors.privacyGreen);
      case LiveEventType.microphone:
        return (Icons.mic_rounded, const Color(0xFF38BDF8));
      case LiveEventType.location:
        return (Icons.my_location_rounded, AppColors.privacyGreen);
      case LiveEventType.aiScanning:
        return (Icons.water_drop_rounded, const Color(0xFF38BDF8));
      case LiveEventType.aiComplete:
        return (Icons.check_circle_rounded, AppColors.privacyGreen);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(liveNotificationProvider);
    final perms = ref.watch(devicePermissionsProvider);
    final expanded = live.islandExpanded;
    final (icon, accent) = _visual(live.currentType);

    // Inspect real Android display cutout bounds if exposed by OS
    final mq = MediaQuery.of(context);
    double cutoutWidth = 0;
    for (final f in mq.displayFeatures) {
      if (f.type == DisplayFeatureType.cutout && f.bounds.width > cutoutWidth) {
        cutoutWidth = f.bounds.width;
      }
    }
    final compactWidth = (cutoutWidth > 0 ? cutoutWidth + 132.0 : 168.0).clamp(158.0, 230.0);

    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          ref.read(liveNotificationProvider.notifier).toggleExpanded();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutBack,
          width: expanded ? (mq.size.width - 32).clamp(280.0, 356.0) : compactWidth,
          height: expanded ? 104 : 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF0B1424).withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(expanded ? 26 : 34),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.24),
              width: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0B2545).withValues(alpha: 0.22),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: expanded
                ? Column(
                    key: const ValueKey('island_expanded'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Icon(icon, color: accent, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  live.status,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  live.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                            icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 17),
                            onPressed: () => ref.read(liveNotificationProvider.notifier).collapse(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _CutoutChip(
                            label: 'Cam: ${perms.camera.isGranted ? "Allowed" : "Off"}',
                            active: perms.camera.isGranted,
                          ),
                          _CutoutChip(
                            label: 'Mic: ${perms.microphone.isGranted ? "Allowed" : "Off"}',
                            active: perms.microphone.isGranted,
                          ),
                          _CutoutChip(
                            label: 'Privacy: Protected',
                            active: true,
                          ),
                        ],
                      ),
                    ],
                  )
                : Row(
                    key: const ValueKey('island_compact'),
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, color: accent, size: 14),
                          const SizedBox(width: 6),
                          const Text(
                            'PRIVACY AI',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: perms.camera.isGranted ? AppColors.privacyGreen : const Color(0xFF38BDF8),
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

class _CutoutChip extends StatelessWidget {
  final String label;
  final bool active;
  const _CutoutChip({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? const Color(0xFF38BDF8) : Colors.white60,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
