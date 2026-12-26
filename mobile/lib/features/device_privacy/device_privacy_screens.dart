import 'dart:async';
import 'dart:convert';
import 'dart:io';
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
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cyber_3d_visuals.dart';
import '../../core/widgets/pg_widgets.dart';
import '../gaming/gaming_state.dart';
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
                      'Photos, audio clips, and location snapshots are saved privately on this device only when you tap save/capture/record. Sensors stay off otherwise.',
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
              title: 'CAMERA VAULT',
              subtitle: 'Permission: ${_statusLabel(perm.camera)} • Capture & save photos in app',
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
              title: 'LOCATION VAULT',
              subtitle: 'Scope: While In Use • Save location snapshots locally',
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
              title: 'AUDIO VAULT',
              subtitle: 'Permission: ${_statusLabel(perm.microphone)} • Record & save clips in app',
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
              Text(actionLabel, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward_rounded, size: 15, color: color),
            ],
          ),
        ],
      ),
    );
  }
}

/// CAMERA ACCESS MODULE — Saves captured photos permanently in app documents
class CameraAccessScreen extends ConsumerStatefulWidget {
  const CameraAccessScreen({super.key});

  @override
  ConsumerState<CameraAccessScreen> createState() => _CameraAccessScreenState();
}

class _CameraAccessScreenState extends ConsumerState<CameraAccessScreen> {
  CameraController? _cameraCtrl;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  String _mode = 'Photo'; // Photo | Video | Scan
  bool _previewActive = false;
  bool _capturing = false;
  List<String> _savedPhotos = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSavedPhotos();
  }

  Future<void> _loadSavedPhotos() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('pg_saved_photos') ?? [];
    if (mounted) setState(() => _savedPhotos = list);
  }

  Future<void> _deletePhoto(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final next = _savedPhotos.where((p) => p != path).toList();
    await prefs.setStringList('pg_saved_photos', next);
    if (!kIsWeb) {
      final f = File(path);
      if (await f.exists()) await f.delete();
    }
    if (mounted) setState(() => _savedPhotos = next);
    await ref.read(gamingProvider.notifier).refreshSavedCount();
  }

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
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _error = 'No camera hardware found on this device.');
        return;
      }
      final ctrl = CameraController(
        _cameras[_cameraIndex % _cameras.length],
        ResolutionPreset.medium,
        enableAudio: false,
      );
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

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) return;
    HapticFeedback.selectionClick();
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _cameraCtrl?.dispose();
    _cameraCtrl = null;
    await _startCamera();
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
      final docDir = await getApplicationDocumentsDirectory();
      final vaultDir = Directory('${docDir.path}/pg_photos');
      if (!await vaultDir.exists()) await vaultDir.create(recursive: true);
      final destPath = '${vaultDir.path}/photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(file.path).copy(destPath);

      final prefs = await SharedPreferences.getInstance();
      final next = [destPath, ..._savedPhotos];
      await prefs.setStringList('pg_saved_photos', next);
      await ref.read(gamingProvider.notifier).refreshSavedCount();

      ref.read(devicePermissionsProvider.notifier).setActiveSensor(
            LiveIslandStatus.cameraAccess,
            'Photo saved to app vault',
            'Camera Capture Saved',
          );
      if (mounted) {
        setState(() => _savedPhotos = next);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo saved in PrivacyGuard AI Vault!')),
        );
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final perm = ref.watch(devicePermissionsProvider);
    final notifier = ref.read(devicePermissionsProvider.notifier);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Camera Vault'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PrivacyLiveIsland(),
          const SizedBox(height: 16),
          // Apple Liquid Glass Camera Panel (matches reference layout)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E222A).withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22), width: 1.1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              children: [
                // Top Glass Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 16),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Camera',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: perm.camera.isGranted ? AppColors.privacyGreen : AppColors.mistGrey,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            perm.camera.isGranted ? 'Permission Granted' : _statusLabel(perm.camera),
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Main Row: Rounded Viewfinder with Corner Brackets + Right Mode Pills
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 7,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: AspectRatio(
                          aspectRatio: 1.35,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (_previewActive && _cameraCtrl != null && _cameraCtrl!.value.isInitialized)
                                CameraPreview(_cameraCtrl!)
                              else
                                Container(
                                  color: const Color(0xFF14171D),
                                  child: const Center(child: CameraLens3D(size: 76)),
                                ),
                              // Clean white corner brackets (matches reference)
                              const IgnorePointer(child: CustomPaint(painter: _CornerBracketsPainter())),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          for (final entry in [
                            ('Photo', Icons.camera_alt_outlined),
                            ('Video', Icons.videocam_outlined),
                            ('Scan', Icons.qr_code_scanner_rounded),
                          ])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _mode = entry.$1);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: _mode == entry.$1
                                        ? AppColors.privacyGreen.withValues(alpha: 0.72)
                                        : Colors.white.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: _mode == entry.$1
                                          ? Colors.white.withValues(alpha: 0.45)
                                          : Colors.white.withValues(alpha: 0.14),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(entry.$2, color: Colors.white, size: 15),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          entry.$1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Bottom Controls: Gallery | Double-Ring White Shutter | Flip Camera
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GestureDetector(
                      onTap: _previewActive ? _stopCamera : null,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: Icon(
                          _previewActive ? Icons.close_rounded : Icons.photo_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _previewActive ? _capture : _startCamera,
                      child: Container(
                        width: 68,
                        height: 68,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.2),
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: _capturing
                              ? const Padding(
                                  padding: EdgeInsets.all(14),
                                  child: CircularProgressIndicator(strokeWidth: 2.2, color: Color(0xFF17191E)),
                                )
                              : null,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _previewActive ? _flipCamera : _startCamera,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: const Icon(Icons.sync_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            PremiumGlassCard(
              child: Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
            ),
          ],
          if (perm.camera.isPermanentlyDenied) ...[
            const SizedBox(height: 10),
            PgSecondaryButton(
              label: 'Open OS Settings',
              icon: Icons.settings_rounded,
              onPressed: () => notifier.openOsSettings(),
            ),
          ],
          const SizedBox(height: 22),
          Text(
            'SAVED PHOTOS (${_savedPhotos.length})',
            style: const TextStyle(
              color: Color(0xFF00F0A0),
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          if (_savedPhotos.isEmpty)
            const PremiumGlassCard(
              child: Text('No saved photos yet. Capture a photo above to store it privately in the app.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 12)),
            )
          else
            ..._savedPhotos.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PremiumGlassCard(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: kIsWeb
                            ? const Icon(Icons.image_rounded, size: 52, color: AppColors.electricEmerald)
                            : Image.file(File(p), width: 56, height: 56, fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 42)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          p.split(Platform.pathSeparator).last,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error),
                        onPressed: () => _deletePhoto(p),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// LOCATION ACCESS MODULE — Saves location snapshots locally in app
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
  List<Map<String, dynamic>> _savedLocations = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _radarCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
    _loadSavedLocations();
  }

  Future<void> _loadSavedLocations() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('pg_saved_locations') ?? [];
    final decoded = raw.map((s) => jsonDecode(s) as Map<String, dynamic>).toList();
    if (mounted) setState(() => _savedLocations = decoded);
  }

  Future<void> _saveCurrentLocation() async {
    if (_position == null) return;
    final entry = {
      'lat': _position!.latitude,
      'lon': _position!.longitude,
      'accuracy': _position!.accuracy.round(),
      'saved_at': DateTime.now().toIso8601String(),
    };
    final next = [entry, ..._savedLocations];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('pg_saved_locations', next.map(jsonEncode).toList());
    await ref.read(gamingProvider.notifier).refreshSavedCount();
    if (mounted) {
      setState(() => _savedLocations = next);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location snapshot saved privately in app!')),
      );
    }
  }

  Future<void> _deleteLocation(int index) async {
    final next = [..._savedLocations]..removeAt(index);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('pg_saved_locations', next.map(jsonEncode).toList());
    await ref.read(gamingProvider.notifier).refreshSavedCount();
    if (mounted) setState(() => _savedLocations = next);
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
        'Accuracy ±${pos.accuracy.round()}m (on-device)',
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
      appBar: const CustomAppBar(title: 'Location Vault'),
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
                  size: const Size.square(160),
                  painter: _RadarPainter(_radarCtrl.value),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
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
                if (_position != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.electricEmerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Lat: ${_position!.latitude.toStringAsFixed(5)}, Lon: ${_position!.longitude.toStringAsFixed(5)}\nAccuracy: ±${_position!.accuracy.round()} meters',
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
          const SizedBox(height: 14),
          PgPrimaryButton(
            label: _locating ? 'Checking Location...' : 'Verify Current Location',
            icon: Icons.radar_rounded,
            loading: _locating,
            onPressed: _fetchLocation,
          ),
          if (_position != null) ...[
            const SizedBox(height: 10),
            PgSecondaryButton(
              label: 'Save Location Snapshot in App',
              icon: Icons.bookmark_add_rounded,
              onPressed: _saveCurrentLocation,
            ),
          ],
          const SizedBox(height: 22),
          Text(
            'SAVED LOCATIONS (${_savedLocations.length})',
            style: const TextStyle(
              color: Color(0xFFD5FF63),
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          if (_savedLocations.isEmpty)
            const PremiumGlassCard(
              child: Text('No saved locations yet. Verify and tap Save Location Snapshot.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 12)),
            )
          else
            ...List.generate(_savedLocations.length, (i) {
              final loc = _savedLocations[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PremiumGlassCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_rounded, color: AppColors.neonLime),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${(loc['lat'] as num).toStringAsFixed(4)}, ${(loc['lon'] as num).toStringAsFixed(4)} (±${loc['accuracy']}m)',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                            Text(
                              '${loc['saved_at']}'.split('.').first,
                              style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error),
                        onPressed: () => _deleteLocation(i),
                      ),
                    ],
                  ),
                ),
              );
            }),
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

/// MICROPHONE ACCESS MODULE — Saves recorded audio files permanently in app documents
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
  List<String> _savedAudio = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _loadSavedAudio();
  }

  Future<void> _loadSavedAudio() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('pg_saved_audio') ?? [];
    if (mounted) setState(() => _savedAudio = list);
  }

  Future<void> _deleteAudio(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final next = _savedAudio.where((p) => p != path).toList();
    await prefs.setStringList('pg_saved_audio', next);
    if (!kIsWeb) {
      final f = File(path);
      if (await f.exists()) await f.delete();
    }
    if (mounted) setState(() => _savedAudio = next);
    await ref.read(gamingProvider.notifier).refreshSavedCount();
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
      if (path != null) {
        final prefs = await SharedPreferences.getInstance();
        final next = [path, ..._savedAudio];
        await prefs.setStringList('pg_saved_audio', next);
        await ref.read(gamingProvider.notifier).refreshSavedCount();
        if (mounted) {
          setState(() {
            _recording = false;
            _savedAudio = next;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Audio clip saved in PrivacyGuard AI Vault!')),
          );
        }
      } else if (mounted) {
        setState(() => _recording = false);
      }
      return;
    }

    final status = await notifier.requestPermission(Permission.microphone, 'Microphone');
    if (!status.isGranted) {
      setState(() => _error = 'Microphone permission denied.');
      return;
    }
    if (kIsWeb) {
      setState(() => _error = 'Audio recording is available on Android/iOS.');
      return;
    }

    try {
      final docDir = await getApplicationDocumentsDirectory();
      final vaultDir = Directory('${docDir.path}/pg_audio');
      if (!await vaultDir.exists()) await vaultDir.create(recursive: true);
      final outPath = '${vaultDir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(), path: outPath);
      notifier.setActiveSensor(
        LiveIslandStatus.microphoneAccess,
        'Recording audio to app vault',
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
      appBar: const CustomAppBar(title: 'Audio Vault'),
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
                      child: Text('Microphone Studio', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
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
                  _recording ? 'Recording: ${_seconds}s (saving to app vault)' : 'Microphone is off',
                  style: TextStyle(
                    color: _recording ? AppColors.electricPurple : AppColors.mutedSilver,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          PgPrimaryButton(
            label: _recording ? 'Stop & Save Audio Clip' : 'Record Audio Clip',
            icon: _recording ? Icons.stop_rounded : Icons.mic_rounded,
            onPressed: _toggleRecord,
          ),
          const SizedBox(height: 22),
          Text(
            'SAVED AUDIO CLIPS (${_savedAudio.length})',
            style: const TextStyle(
              color: Color(0xFF9B5CFF),
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          if (_savedAudio.isEmpty)
            const PremiumGlassCard(
              child: Text('No saved audio clips yet. Tap Record Audio Clip to save locally.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 12)),
            )
          else
            ..._savedAudio.map(
              (a) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PremiumGlassCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.audiotrack_rounded, color: AppColors.electricPurple),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          a.split(Platform.pathSeparator).last,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error),
                        onPressed: () => _deleteAudio(a),
                      ),
                    ],
                  ),
                ),
              ),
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
    const bars = 24;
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

class _CornerBracketsPainter extends CustomPainter {
  const _CornerBracketsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.90)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const len = 18.0;
    const pad = 12.0;
    final w = size.width;
    final h = size.height;

    // Top-left
    canvas.drawLine(const Offset(pad, pad), const Offset(pad + len, pad), p);
    canvas.drawLine(const Offset(pad, pad), const Offset(pad, pad + len), p);
    // Top-right
    canvas.drawLine(Offset(w - pad - len, pad), Offset(w - pad, pad), p);
    canvas.drawLine(Offset(w - pad, pad), Offset(w - pad, pad + len), p);
    // Bottom-left
    canvas.drawLine(Offset(pad, h - pad - len), Offset(pad, h - pad), p);
    canvas.drawLine(Offset(pad, h - pad), Offset(pad + len, h - pad), p);
    // Bottom-right
    canvas.drawLine(Offset(w - pad - len, h - pad), Offset(w - pad, h - pad), p);
    canvas.drawLine(Offset(w - pad, h - pad - len), Offset(w - pad, h - pad), p);
  }

  @override
  bool shouldRepaint(covariant _CornerBracketsPainter old) => false;
}
