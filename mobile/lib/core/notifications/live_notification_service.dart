import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  LiveNotificationNotifier() : super(const LiveNotificationState());
  Timer? _collapseTimer;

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
    state = state.copyWith(
      status: title,
      subtitle: detail,
      currentType: type,
      islandExpanded: autoExpand ? true : state.islandExpanded,
      history: [item, ...state.history].take(30).toList(),
    );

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

  void markAllRead() {
    state = state.copyWith(
      history: state.history.map((n) => n.copyWith(read: true)).toList(),
    );
  }

  void dismiss(String id) {
    state = state.copyWith(
      history: state.history.where((n) => n.id != id).toList(),
    );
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
