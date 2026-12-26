import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'live_notification_service.dart';

/// Manages the 5-Minute Assessment Reminder — Test Mode.
/// Issues reminders every 5 minutes while the app is active (respecting
/// Android notification permissions and user consent), and stops immediately when disabled.
class AssessmentReminderNotifier extends StateNotifier<bool> {
  final Ref _ref;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  Timer? _timer;
  bool _initialized = false;

  static const _prefKey = 'pg_five_min_reminder_enabled';
  static const _channelId = 'privacy_assessment_reminders';
  static const _channelName = 'Privacy Assessment Reminders';

  AssessmentReminderNotifier(this._ref) : super(false) {
    _restore();
  }

  Future<void> _ensureInit({void Function(String?)? onTapRoute}) async {
    if (_initialized || kIsWeb) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: androidInit),
      onDidReceiveNotificationResponse: (resp) {
        onTapRoute?.call(resp.payload);
      },
    );
    _initialized = true;
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool(_prefKey) ?? false;
    if (saved) {
      await setEnabled(true, skipPermissionPrompt: true);
    }
  }

  Future<bool> setEnabled(bool enable, {bool skipPermissionPrompt = false}) async {
    final prefs = await SharedPreferences.getInstance();
    if (!enable) {
      _timer?.cancel();
      _timer = null;
      state = false;
      await prefs.setBool(_prefKey, false);
      if (!kIsWeb) {
        try {
          await _plugin.cancel(8905);
        } catch (_) {}
      }
      return true;
    }

    if (!kIsWeb && !skipPermissionPrompt) {
      final status = await Permission.notification.request();
      if (!status.isGranted) {
        state = false;
        await prefs.setBool(_prefKey, false);
        return false;
      }
    }

    await _ensureInit();
    state = true;
    await prefs.setBool(_prefKey, true);

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 5), (_) {
      _triggerReminder();
    });
    return true;
  }

  Future<void> triggerTestNow() => _triggerReminder();

  Future<void> _triggerReminder() async {
    _ref.read(liveNotificationProvider.notifier).emit(
          title: 'Privacy Assessment Reminder',
          detail: '5-Minute Test Mode: Tap to run your Privacy Behavior Assessment.',
          type: LiveEventType.aiScanning,
        );
    if (kIsWeb) return;
    try {
      await _ensureInit();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Configurable 5-minute assessment reminders (Test Mode)',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _plugin.show(
        8905,
        'Privacy AI — Assessment Reminder',
        'Time for your scheduled privacy behavior check. Tap to start.',
        details,
        payload: '/assessment/intro',
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final assessmentReminderProvider =
    StateNotifierProvider<AssessmentReminderNotifier, bool>(
  (ref) => AssessmentReminderNotifier(ref),
);
