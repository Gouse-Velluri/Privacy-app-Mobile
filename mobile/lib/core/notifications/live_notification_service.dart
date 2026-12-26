import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum LiveEventType {
  init,
  authSuccess,
  authError,
  camera,
  microphone,
  location,
  aiScanning,
  aiComplete,
  privacyRisk,
}

class LiveAppNotification {
  final String id;
  final String title;
  final String detail;
  final LiveEventType type;
  final DateTime timestamp;
  final bool read;

  const LiveAppNotification({
    required this.id,
    required this.title,
    required this.detail,
    required this.type,
    required this.timestamp,
    this.read = false,
  });

  LiveAppNotification copyWith({bool? read}) => LiveAppNotification(
        id: id,
        title: title,
        detail: detail,
        type: type,
        timestamp: timestamp,
        read: read ?? this.read,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'detail': detail,
        'type': type.index,
        'timestamp': timestamp.toIso8601String(),
        'read': read,
      };

  factory LiveAppNotification.fromJson(Map<String, dynamic> j) => LiveAppNotification(
        id: j['id']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        detail: j['detail']?.toString() ?? '',
        type: LiveEventType.values[(j['type'] as int? ?? 0).clamp(0, LiveEventType.values.length - 1)],
        timestamp: DateTime.tryParse(j['timestamp']?.toString() ?? '') ?? DateTime.now(),
        read: j['read'] == true,
      );
}

class LiveNotificationState {
  final String status;
  final String subtitle;
  final LiveEventType currentType;
  final bool islandExpanded;
  final List<LiveAppNotification> history;

  const LiveNotificationState({
    this.status = 'Privacy AI is initializing',
    this.subtitle = 'Preparing secure workspace',
    this.currentType = LiveEventType.init,
    this.islandExpanded = false,
    this.history = const [],
  });

  int get unreadCount => history.where((n) => !n.read).length;

  LiveNotificationState copyWith({
    String? status,
    String? subtitle,
    LiveEventType? currentType,
    bool? islandExpanded,
    List<LiveAppNotification>? history,
  }) =>
      LiveNotificationState(
        status: status ?? this.status,
        subtitle: subtitle ?? this.subtitle,
        currentType: currentType ?? this.currentType,
        islandExpanded: islandExpanded ?? this.islandExpanded,
        history: history ?? this.history,
      );
}

class LiveNotificationNotifier extends StateNotifier<LiveNotificationState> {
  LiveNotificationNotifier() : super(const LiveNotificationState()) {
    _load();
  }

  static const _prefKey = 'pg_live_notifications_v1';
  Timer? _collapseTimer;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_prefKey) ?? [];
      final items = raw
          .map((s) => LiveAppNotification.fromJson(Map<String, dynamic>.from(jsonDecode(s))))
          .toList();
      if (mounted && items.isNotEmpty) {
        state = state.copyWith(history: items);
      }
    } catch (_) {}
  }

  Future<void> _save(List<LiveAppNotification> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_prefKey, items.map((e) => jsonEncode(e.toJson())).toList());
    } catch (_) {}
  }

  void emit({
    required String title,
    required String detail,
    required LiveEventType type,
    bool autoExpand = true,
  }) {
    final item = LiveAppNotification(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      detail: detail,
      type: type,
      timestamp: DateTime.now(),
    );
    final nextHistory = [item, ...state.history].take(30).toList();
    state = state.copyWith(
      status: title,
      subtitle: detail,
      currentType: type,
      islandExpanded: autoExpand ? true : state.islandExpanded,
      history: nextHistory,
    );
    _save(nextHistory);

    if (autoExpand) {
      _collapseTimer?.cancel();
      _collapseTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) state = state.copyWith(islandExpanded: false);
      });
    }
  }

  void toggleExpanded() {
    _collapseTimer?.cancel();
    state = state.copyWith(islandExpanded: !state.islandExpanded);
  }

  void collapse() {
    _collapseTimer?.cancel();
    if (state.islandExpanded) {
      state = state.copyWith(islandExpanded: false);
    }
  }

  void markRead(String id) {
    final next = state.history.map((n) => n.id == id ? n.copyWith(read: true) : n).toList();
    state = state.copyWith(history: next);
    _save(next);
  }

  void markAllRead() {
    final next = state.history.map((n) => n.copyWith(read: true)).toList();
    state = state.copyWith(history: next);
    _save(next);
  }

  void dismiss(String id) {
    final next = state.history.where((n) => n.id != id).toList();
    state = state.copyWith(history: next);
    _save(next);
  }

  @override
  void dispose() {
    _collapseTimer?.cancel();
    super.dispose();
  }
}

final liveNotificationProvider =
    StateNotifierProvider<LiveNotificationNotifier, LiveNotificationState>(
  (ref) => LiveNotificationNotifier(),
);
