import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/theme/app_colors.dart';
import 'permission_state.dart';

/// Dynamic Island-inspired floating interactive privacy pill.
/// Displays only PrivacyGuard AI's own OS-exposed runtime permissions and
/// explicit user-triggered sensor sessions (never claims system-wide spying).
class PrivacyLiveIsland extends ConsumerStatefulWidget {
  const PrivacyLiveIsland({super.key});

  @override
  ConsumerState<PrivacyLiveIsland> createState() => _PrivacyLiveIslandState();
}

class _PrivacyLiveIslandState extends ConsumerState<PrivacyLiveIsland>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  (Color, IconData, String) _statusVisual(LiveIslandStatus s) {
    switch (s) {
      case LiveIslandStatus.normal:
        return (AppColors.electricEmerald, Icons.shield_rounded, 'Live Privacy Ready');
      case LiveIslandStatus.permissionRequest:
        return (AppColors.neonLime, Icons.touch_app_rounded, 'Permission Prompt');
      case LiveIslandStatus.cameraAccess:
        return (AppColors.electricEmerald, Icons.camera_alt_rounded, 'Camera Preview Active');
      case LiveIslandStatus.microphoneAccess:
        return (AppColors.electricPurple, Icons.mic_rounded, 'Microphone Recording');
      case LiveIslandStatus.locationAccess:
        return (AppColors.neonLime, Icons.my_location_rounded, 'Location Check Active');
      case LiveIslandStatus.permissionDenied:
        return (AppColors.warning, Icons.warning_amber_rounded, 'Permission Denied');
      case LiveIslandStatus.permissionPermanentlyDenied:
        return (AppColors.error, Icons.settings_suggest_rounded, 'Settings Required');
      case LiveIslandStatus.monitoringUnavailable:
        return (AppColors.mutedSilver, Icons.info_outline_rounded, 'Monitoring Unavailable');
    }
  }

  @override
  Widget build(BuildContext context) {
    final permState = ref.watch(devicePermissionsProvider);
    final (accent, icon, defaultLabel) = _statusVisual(permState.islandStatus);

    return RepaintBoundary(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          setState(() => _expanded = !_expanded);
          if (_expanded) {
            ref.read(devicePermissionsProvider.notifier).refreshAll();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 340),
          curve: Curves.easeOutBack,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_expanded ? 26 : 36),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: _expanded ? 0.25 : 0.16),
                blurRadius: _expanded ? 24 : 14,
                spreadRadius: -3,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_expanded ? 26 : 36),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: _expanded ? 18 : 14,
                  vertical: _expanded ? 16 : 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.deepBlack.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(_expanded ? 26 : 36),
                  border: Border.all(
                    color: accent.withValues(alpha: _expanded ? 0.55 : 0.38),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Collapsed / Header Row
                    Row(
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Container(
                            key: ValueKey(permState.islandStatus),
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, color: accent, size: 16),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                defaultLabel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                permState.statusMessage,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.mutedSilver,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _pulseCtrl,
                          builder: (_, __) => Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent.withValues(alpha: 0.5 + 0.5 * _pulseCtrl.value),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.6),
                                  blurRadius: 6 + 4 * _pulseCtrl.value,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (permState.deniedCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.neonLime.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${permState.grantedCount}/4',
                              style: const TextStyle(
                                color: AppColors.neonLime,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        const SizedBox(width: 4),
                        Icon(
                          _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                          color: AppColors.mutedSilver,
                          size: 18,
                        ),
                      ],
                    ),

                    // Expanded Panel
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(color: AppColors.border, height: 1),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                _MiniPermTile(
                                  label: 'Camera',
                                  icon: Icons.camera_alt_rounded,
                                  status: permState.camera,
                                  onTap: () => context.push('/device-privacy/camera'),
                                ),
                                const SizedBox(width: 8),
                                _MiniPermTile(
                                  label: 'Mic',
                                  icon: Icons.mic_rounded,
                                  status: permState.microphone,
                                  onTap: () => context.push('/device-privacy/microphone'),
                                ),
                                const SizedBox(width: 8),
                                _MiniPermTile(
                                  label: 'Location',
                                  icon: Icons.location_on_rounded,
                                  status: permState.location,
                                  onTap: () => context.push('/device-privacy/location'),
                                ),
                                const SizedBox(width: 8),
                                _MiniPermTile(
                                  label: 'Alerts',
                                  icon: Icons.notifications_rounded,
                                  status: permState.notification,
                                  onTap: () => context.push('/settings/notifications'),
                                ),
                              ],
                            ),
                            if (permState.activity.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Text(
                                'RECENT PERMISSION ACTIVITY',
                                style: TextStyle(
                                  color: AppColors.mutedSilver,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ...permState.activity.take(2).map(
                                    (a) => Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.circle, size: 5, color: AppColors.electricEmerald),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              '${a.title}: ${a.detail}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(color: AppColors.metallicSilver, fontSize: 11),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                            ],
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton.icon(
                                    onPressed: () => context.push('/device-privacy'),
                                    icon: const Icon(Icons.security_rounded, size: 15, color: AppColors.electricEmerald),
                                    label: const Text(
                                      'Device Privacy Hub',
                                      style: TextStyle(color: AppColors.electricEmerald, fontSize: 12, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => ref.read(devicePermissionsProvider.notifier).openOsSettings(),
                                  icon: const Icon(Icons.tune_rounded, size: 15, color: AppColors.electricPurple),
                                  label: const Text(
                                    'OS Settings',
                                    style: TextStyle(color: AppColors.electricPurple, fontSize: 12, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            const Text(
                              'Shows only PrivacyGuard AI runtime permissions exposed by the OS (no background spying on other apps).',
                              style: TextStyle(color: AppColors.mutedSilver, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                      crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 240),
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

class _MiniPermTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final PermissionStatus status;
  final VoidCallback onTap;

  const _MiniPermTile({
    required this.label,
    required this.icon,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final granted = status.isGranted;
    final permDenied = status.isPermanentlyDenied;
    final color = granted
        ? AppColors.electricEmerald
        : permDenied
            ? AppColors.error
            : AppColors.neonLime;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
              ),
              Text(
                granted ? 'Allowed' : (permDenied ? 'Blocked' : 'Ask'),
                style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
