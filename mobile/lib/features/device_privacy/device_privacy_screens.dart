import 'dart:async';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cyber_3d_visuals.dart';
import '../../core/widgets/pg_widgets.dart';
import 'permission_state.dart';
import 'privacy_live_island.dart';

String _statusLabel(PermissionStatus s) {
  if (s.isGranted) return 'Granted';
  if (s.isPermanentlyDenied) return 'Permanently Denied';
  if (s.isRestricted) return 'Restricted';
  if (s.isLimited) return 'Limited';
  return 'Not Granted';
}

Color _statusColor(PermissionStatus s) {
  if (s.isGranted) return AppColors.electricEmerald;
  if (s.isPermanentlyDenied) return AppColors.error;
  return AppColors.neonLime;
}

/// Device Privacy Dashboard — Camera, Location, Microphone & Notification Permissions
class DevicePrivacyDashboardScreen extends ConsumerWidget {
  const DevicePrivacyDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perm = ref.watch(devicePermissionsProvider);
    final notifier = ref.read(devicePermissionsProvider.notifier);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Device Privacy Hub',
        actions: [
          NeonIconButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Refresh OS Permissions',
            onPressed: () => notifier.refreshAll(),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PrivacyLiveIsland(),
          const SizedBox(height: 16),
          PgStaggerIn(
            index: 0,
            child: PremiumGlassCard(
              glowColor: AppColors.electricPurple,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.electricPurple.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.verified_user_rounded, color: AppColors.electricPurple),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'A granted permission does not mean the camera, microphone, or location is currently being accessed. Sensors activate only when you explicitly start them.',
                      style: TextStyle(color: AppColors.mutedSilver, fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          PgStaggerIn(
            index: 1,
            child: _PermissionModuleCard(
              title: 'CAMERA',
              subtitle: 'Permission: ${_statusLabel(perm.camera)} • Sensor: Idle unless started',
              icon: Icons.camera_alt_rounded,
              status: perm.camera,
              actionLabel: 'Open Camera Module',
              onTap: () => context.push('/device-privacy/camera'),
            ),
          ),
          const SizedBox(height: 12),
          PgStaggerIn(
            index: 2,
            child: _PermissionModuleCard(
              title: 'LOCATION',
              subtitle: 'Scope: While In Use • Permission: ${_statusLabel(perm.location)}',
              icon: Icons.my_location_rounded,
              status: perm.location,
              actionLabel: 'Open Location Radar',
              onTap: () => context.push('/device-privacy/location'),
            ),
          ),
          const SizedBox(height: 12),
          PgStaggerIn(
            index: 3,
            child: _PermissionModuleCard(
              title: 'MICROPHONE',
              subtitle: 'Permission: ${_statusLabel(perm.microphone)} • Recording: Off by default',
              icon: Icons.mic_rounded,
              status: perm.microphone,
              actionLabel: 'Open Microphone Studio',
              onTap: () => context.push('/device-privacy/microphone'),
            ),
          ),
          const SizedBox(height: 12),
          PgStaggerIn(
            index: 4,
            child: _PermissionModuleCard(
              title: 'NOTIFICATIONS',
              subtitle: 'Android 13+ / iOS Alerts • ${_statusLabel(perm.notification)}',
              icon: Icons.notifications_active_rounded,
              status: perm.notification,
              actionLabel: perm.notification.isGranted ? 'Configure Alerts' : 'Request Alert Permission',
              onTap: () async {
                if (perm.notification.isGranted) {
                  context.push('/settings/notifications');
                } else {
                  await notifier.requestPermission(Permission.notification, 'Notification');
                }
              },
            ),
          ),
          const SizedBox(height: 18),
          PgSecondaryButton(
            label: 'Open System App Settings',
            icon: Icons.settings_applications_rounded,
            onPressed: () => notifier.openOsSettings(),
          ),
        ],
      ),
    );
  }
}

class _PermissionModuleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final PermissionStatus status;
  final String actionLabel;
  final VoidCallback onTap;

  const _PermissionModuleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.status,
    required this.actionLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return PremiumGlassCard(
      glowColor: color,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 0.6)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12)),
                  ],
                ),
              ),
              PgBadge(text: _statusLabel(status), color: color),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                actionLabel,
                style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
              ),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward_rounded, size: 15, color: color),
            ],
          ),
        ],
      ),
    );
  }
}

/// CAMERA ACCESS MODULE
class CameraAccessScreen extends ConsumerStatefulWidget {
  const CameraAccessScreen({super.key});

  @override
  ConsumerState<CameraAccessScreen> createState() => _CameraAccessScreenState();
}

class _CameraAccessScreenState extends ConsumerState<CameraAccessScreen> {
  CameraController? _cameraCtrl;
  bool _previewActive = false;
  bool _capturing = false;
  String? _lastCapturePath;
  String? _error;

  @override
  void dispose() {
    _cameraCtrl?.dispose();
    super.dispose();
  }

  Future<void> _startCamera() async {
    final notifier = ref.read(devicePermissionsProvider.notifier);
    final status = await notifier.requestPermission(Permission.camera, 'Camera');
    if (!status.isGranted) {
      setState(() => _error = status.isPermanentlyDenied
          ? 'Camera permanently denied. Enable it in OS Settings.'
          : 'Camera permission was not granted.');
      return;
    }
    if (kIsWeb) {
      setState(() => _error = 'Camera hardware preview is available on Android/iOS.');
      return;
    }
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _error = 'No camera hardware found on this device.');
        return;
      }
      final ctrl = CameraController(cameras.first, ResolutionPreset.medium, enableAudio: false);
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      notifier.setActiveSensor(
        LiveIslandStatus.cameraAccess,
        'User-initiated camera preview active',
        'Camera Preview Started',
      );
      setState(() {
        _cameraCtrl = ctrl;
        _previewActive = true;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = 'Unable to start camera: $e');
    }
  }

  Future<void> _stopCamera() async {
    await _cameraCtrl?.dispose();
    _cameraCtrl = null;
    ref.read(devicePermissionsProvider.notifier).resetToIdle();
    if (mounted) setState(() => _previewActive = false);
  }

  Future<void> _capture() async {
    if (_cameraCtrl == null || !_cameraCtrl!.value.isInitialized || _capturing) return;
    HapticFeedback.mediumImpact();
    setState(() => _capturing = true);
    try {
      final file = await _cameraCtrl!.takePicture();
      ref.read(devicePermissionsProvider.notifier).setActiveSensor(
            LiveIslandStatus.cameraAccess,
            'Photo captured locally',
            'Camera Capture',
          );
      if (mounted) setState(() => _lastCapturePath = file.path);
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final perm = ref.watch(devicePermissionsProvider);
    final notifier = ref.read(devicePermissionsProvider.notifier);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Camera Access Module'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PrivacyLiveIsland(),
          const SizedBox(height: 16),
          PremiumGlassCard(
            glowColor: _statusColor(perm.camera),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.camera_alt_rounded, color: AppColors.electricEmerald),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('Camera Permission Status', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                    PgBadge(text: _statusLabel(perm.camera), color: _statusColor(perm.camera)),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'PrivacyGuard AI never activates your camera in the background. Preview starts only when you tap "Start Camera Preview".',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_previewActive && _cameraCtrl != null && _cameraCtrl!.value.isInitialized) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.electricEmerald, width: 2),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: AspectRatio(
                  aspectRatio: _cameraCtrl!.value.aspectRatio,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CameraPreview(_cameraCtrl!),
                      const ScanningLineOverlay(),
                      const Positioned(
                        top: 12,
                        left: 12,
                        child: PgBadge(text: 'LIVE PREVIEW', color: AppColors.electricEmerald),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: _capture,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.emeraldLimeGradient,
                      boxShadow: AppTheme.emeraldGlowShadow(opacity: 0.45),
                    ),
                    child: Icon(
                      _capturing ? Icons.hourglass_top_rounded : Icons.camera_rounded,
                      color: AppColors.deepBlack,
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                NeonIconButton(
                  icon: Icons.stop_rounded,
                  color: AppColors.error,
                  tooltip: 'Stop Camera Preview',
                  onPressed: _stopCamera,
                ),
              ],
            ),
            if (_lastCapturePath != null) ...[
              const SizedBox(height: 12),
              Text(
                'Saved locally: $_lastCapturePath',
                style: const TextStyle(color: AppColors.electricEmerald, fontSize: 11),
              ),
            ],
          ] else ...[
            const Center(child: CameraLens3D(size: 118)),
            const SizedBox(height: 16),
            if (_error != null) ...[
              PremiumGlassCard(
                glowColor: AppColors.error,
                child: Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
              ),
              const SizedBox(height: 14),
            ],
            PgPrimaryButton(
              label: 'Start Camera Preview',
              icon: Icons.videocam_rounded,
              onPressed: _startCamera,
            ),
            if (perm.camera.isPermanentlyDenied) ...[
              const SizedBox(height: 10),
              PgSecondaryButton(
                label: 'Open OS Settings',
                icon: Icons.settings_rounded,
                onPressed: () => notifier.openOsSettings(),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// LOCATION ACCESS MODULE
class LocationAccessScreen extends ConsumerStatefulWidget {
  const LocationAccessScreen({super.key});

  @override
  ConsumerState<LocationAccessScreen> createState() => _LocationAccessScreenState();
}

class _LocationAccessScreenState extends ConsumerState<LocationAccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _radarCtrl;
  Position? _position;
  bool _locating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _radarCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _radarCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchLocation() async {
    final notifier = ref.read(devicePermissionsProvider.notifier);
    final status = await notifier.requestPermission(Permission.locationWhenInUse, 'Location');
    if (!status.isGranted) {
      setState(() => _error = 'Location permission not granted.');
      return;
    }
    setState(() {
      _locating = true;
      _error = null;
    });
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
      );
      notifier.setActiveSensor(
        LiveIslandStatus.locationAccess,
        'Accuracy ±${pos.accuracy.round()}m (on-device only)',
        'Location Verified',
      );
      if (mounted) setState(() => _position = pos);
    } catch (e) {
      if (mounted) setState(() => _error = 'Unable to get location: $e');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final perm = ref.watch(devicePermissionsProvider);
    return Scaffold(
      appBar: const CustomAppBar(title: 'Location Access Module'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PrivacyLiveIsland(),
          const SizedBox(height: 18),
          Center(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _radarCtrl,
                builder: (_, __) => CustomPaint(
                  size: const Size.square(170),
                  painter: _RadarPainter(_radarCtrl.value),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          PremiumGlassCard(
            glowColor: _statusColor(perm.location),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.my_location_rounded, color: AppColors.neonLime),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('While-In-Use Location', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                    PgBadge(text: _statusLabel(perm.location), color: _statusColor(perm.location)),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Location is never collected in the background or stored on our servers. Coordinates are displayed locally only when you tap below.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                ),
                if (_position != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.electricEmerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Lat: ${_position!.latitude.toStringAsFixed(4)}, Lon: ${_position!.longitude.toStringAsFixed(4)}\nAccuracy: ±${_position!.accuracy.round()} meters',
                      style: const TextStyle(color: AppColors.electricEmerald, fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          PgPrimaryButton(
            label: _locating ? 'Checking Location...' : 'Verify Current Location',
            icon: Icons.radar_rounded,
            loading: _locating,
            onPressed: _fetchLocation,
          ),
        ],
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double progress;
  _RadarPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.46;
    for (var i = 0; i < 3; i++) {
      final rProgress = (progress + i / 3) % 1.0;
      canvas.drawCircle(
        c,
        maxR * rProgress,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.electricEmerald.withValues(alpha: (1 - rProgress) * 0.7),
      );
    }
    canvas.drawCircle(c, 18, Paint()..color = AppColors.neonLime.withValues(alpha: 0.25));
    canvas.drawCircle(c, 7, Paint()..color = AppColors.neonLime);
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) => old.progress != progress;
}

/// MICROPHONE ACCESS MODULE
class MicrophoneAccessScreen extends ConsumerStatefulWidget {
  const MicrophoneAccessScreen({super.key});

  @override
  ConsumerState<MicrophoneAccessScreen> createState() => _MicrophoneAccessScreenState();
}

class _MicrophoneAccessScreenState extends ConsumerState<MicrophoneAccessScreen>
    with SingleTickerProviderStateMixin {
  final AudioRecorder _recorder = AudioRecorder();
  late final AnimationController _waveCtrl;
  bool _recording = false;
  int _seconds = 0;
  Timer? _timer;
  String? _savedPath;
  String? _error;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _waveCtrl.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggleRecord() async {
    final notifier = ref.read(devicePermissionsProvider.notifier);
    if (_recording) {
      final path = await _recorder.stop();
      _timer?.cancel();
      _waveCtrl.stop();
      notifier.resetToIdle();
      if (mounted) {
        setState(() {
          _recording = false;
          _savedPath = path;
        });
      }
      return;
    }

    final status = await notifier.requestPermission(Permission.microphone, 'Microphone');
    if (!status.isGranted) {
      setState(() => _error = 'Microphone permission denied.');
      return;
    }
    if (kIsWeb) {
      setState(() => _error = 'Audio test recording is available on Android/iOS.');
      return;
    }

    try {
      final dir = await getTemporaryDirectory();
      final outPath = '${dir.path}/pg_mic_check.m4a';
      await _recorder.start(const RecordConfig(), path: outPath);
      notifier.setActiveSensor(
        LiveIslandStatus.microphoneAccess,
        'User-initiated audio check active',
        'Microphone Recording Started',
      );
      _seconds = 0;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
      _waveCtrl.repeat();
      setState(() {
        _recording = true;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = 'Unable to start recording: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final perm = ref.watch(devicePermissionsProvider);
    return Scaffold(
      appBar: const CustomAppBar(title: 'Microphone Access Module'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PrivacyLiveIsland(),
          const SizedBox(height: 18),
          PremiumGlassCard(
            glowColor: _recording ? AppColors.electricPurple : _statusColor(perm.microphone),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.mic_rounded, color: AppColors.electricPurple),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('Microphone Status', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                    PgBadge(text: _statusLabel(perm.microphone), color: _statusColor(perm.microphone)),
                  ],
                ),
                const SizedBox(height: 14),
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _waveCtrl,
                    builder: (_, __) => CustomPaint(
                      size: const Size(double.infinity, 64),
                      painter: _WavePainter(active: _recording, phase: _waveCtrl.value),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _recording ? 'Recording: ${_seconds}s (local temp only)' : 'Microphone is off',
                  style: TextStyle(
                    color: _recording ? AppColors.electricPurple : AppColors.mutedSilver,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Audio is never recorded silently or in the background.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                ),
                if (_savedPath != null) ...[
                  const SizedBox(height: 8),
                  Text('Last test clip: $_savedPath', style: const TextStyle(color: AppColors.electricEmerald, fontSize: 11)),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          PgPrimaryButton(
            label: _recording ? 'Stop Recording' : 'Start Explicit Audio Check',
            icon: _recording ? Icons.stop_rounded : Icons.mic_rounded,
            onPressed: _toggleRecord,
          ),
        ],
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final bool active;
  final double phase;
  _WavePainter({required this.active, required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final bars = 24;
    final barW = size.width / (bars * 1.8);
    final midY = size.height / 2;
    for (var i = 0; i < bars; i++) {
      final h = active
          ? (0.25 + 0.7 * (0.5 + 0.5 * math.sin(phase * 2 * math.pi + i * 0.55))) * size.height
          : 6.0;
      final x = (i + 0.5) * (size.width / bars);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, midY), width: barW, height: h),
          const Radius.circular(4),
        ),
        Paint()..color = active ? AppColors.electricPurple : AppColors.mutedSilver.withValues(alpha: 0.35),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) => old.active != active || old.phase != phase;
}
