import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/notifications/live_notification_service.dart';

enum LiveIslandStatus {
  normal,
  permissionRequest,
  cameraAccess,
  microphoneAccess,
  locationAccess,
  permissionDenied,
  permissionPermanentlyDenied,
  monitoringUnavailable,
}

class PermissionActivityItem {
  final String title;
  final String detail;
  final DateTime timestamp;

  const PermissionActivityItem({
    required this.title,
    required this.detail,
    required this.timestamp,
  });
}

class DevicePermissionsState {
  final PermissionStatus camera;
  final PermissionStatus location;
  final PermissionStatus microphone;
  final PermissionStatus notification;
  final LiveIslandStatus islandStatus;
  final String statusMessage;
  final List<PermissionActivityItem> activity;
  final bool loading;

  const DevicePermissionsState({
    this.camera = PermissionStatus.denied,
    this.location = PermissionStatus.denied,
    this.microphone = PermissionStatus.denied,
    this.notification = PermissionStatus.denied,
    this.islandStatus = LiveIslandStatus.normal,
    this.statusMessage = 'OS Permissions Ready',
    this.activity = const [],
    this.loading = false,
  });

  int get grantedCount => [camera, location, microphone, notification].where((s) => s.isGranted).length;
  int get deniedCount => [camera, location, microphone, notification].where((s) => s.isDenied || s.isPermanentlyDenied).length;

  DevicePermissionsState copyWith({
    PermissionStatus? camera,
    PermissionStatus? location,
    PermissionStatus? microphone,
    PermissionStatus? notification,
    LiveIslandStatus? islandStatus,
    String? statusMessage,
    List<PermissionActivityItem>? activity,
    bool? loading,
  }) {
    return DevicePermissionsState(
      camera: camera ?? this.camera,
      location: location ?? this.location,
      microphone: microphone ?? this.microphone,
      notification: notification ?? this.notification,
      islandStatus: islandStatus ?? this.islandStatus,
      statusMessage: statusMessage ?? this.statusMessage,
      activity: activity ?? this.activity,
      loading: loading ?? this.loading,
    );
  }
}

class DevicePermissionsNotifier extends StateNotifier<DevicePermissionsState> {
  final Ref _ref;
  DevicePermissionsNotifier(this._ref) : super(const DevicePermissionsState()) {
    refreshAll();
  }

  Future<void> refreshAll() async {
    if (kIsWeb) {
      state = state.copyWith(
        islandStatus: LiveIslandStatus.monitoringUnavailable,
        statusMessage: 'Web mode: native sensor APIs unavailable',
      );
      return;
    }
    state = state.copyWith(loading: true);
    try {
      final cam = await Permission.camera.status;
      final loc = await Permission.locationWhenInUse.status;
      final mic = await Permission.microphone.status;
      final notif = await Permission.notification.status;

      LiveIslandStatus nextStatus = LiveIslandStatus.normal;
      String msg = 'In-App Privacy Guard Active';
      if (cam.isPermanentlyDenied || loc.isPermanentlyDenied || mic.isPermanentlyDenied) {
        nextStatus = LiveIslandStatus.permissionPermanentlyDenied;
        msg = 'Permission requires OS Settings';
      }

      state = state.copyWith(
        camera: cam,
        location: loc,
        microphone: mic,
        notification: notif,
        islandStatus: nextStatus,
        statusMessage: msg,
        loading: false,
      );
    } catch (_) {
      state = state.copyWith(
        islandStatus: LiveIslandStatus.monitoringUnavailable,
        statusMessage: 'Permission status unavailable',
        loading: false,
      );
    }
  }

  void _log(String title, String detail) {
    final item = PermissionActivityItem(
      title: title,
      detail: detail,
      timestamp: DateTime.now(),
    );
    state = state.copyWith(activity: [item, ...state.activity].take(10).toList());
  }

  void setActiveSensor(LiveIslandStatus status, String message, String activityTitle) {
    state = state.copyWith(islandStatus: status, statusMessage: message);
    _log(activityTitle, message);
    final liveType = status == LiveIslandStatus.cameraAccess
        ? LiveEventType.camera
        : status == LiveIslandStatus.microphoneAccess
            ? LiveEventType.microphone
            : LiveEventType.location;
    final liveTitle = status == LiveIslandStatus.cameraAccess
        ? 'Camera is currently active'
        : status == LiveIslandStatus.microphoneAccess
            ? 'Microphone is currently active'
            : 'Location access detected';
    _ref.read(liveNotificationProvider.notifier).emit(
          title: liveTitle,
          detail: message,
          type: liveType,
        );
  }

  void resetToIdle() {
    state = state.copyWith(
      islandStatus: LiveIslandStatus.normal,
      statusMessage: 'In-App Privacy Guard Active',
    );
  }

  Future<PermissionStatus> requestPermission(Permission permission, String label) async {
    if (kIsWeb) return PermissionStatus.denied;
    state = state.copyWith(
      islandStatus: LiveIslandStatus.permissionRequest,
      statusMessage: 'Requesting $label permission...',
    );
    final result = await permission.request();
    await refreshAll();
    if (result.isGranted) {
      _log('$label Granted', 'Authorized by user via OS prompt');
    } else if (result.isPermanentlyDenied) {
      state = state.copyWith(
        islandStatus: LiveIslandStatus.permissionPermanentlyDenied,
        statusMessage: '$label permanently denied — open Settings',
      );
      _log('$label Permanently Denied', 'Enable in OS Settings');
    } else {
      state = state.copyWith(
        islandStatus: LiveIslandStatus.permissionDenied,
        statusMessage: '$label permission denied',
      );
      _log('$label Denied', 'User declined OS permission');
    }
    return result;
  }

  Future<void> openOsSettings() async {
    await openAppSettings();
    _log('Opened OS Settings', 'User navigated to app permission settings');
  }
}

final devicePermissionsProvider =
    StateNotifierProvider<DevicePermissionsNotifier, DevicePermissionsState>(
  (ref) => DevicePermissionsNotifier(ref),
);
