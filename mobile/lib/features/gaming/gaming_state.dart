import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RankTier {
  final String name;
  final int minXp;
  final Color color;
  final IconData icon;

  const RankTier({
    required this.name,
    required this.minXp,
    required this.color,
    required this.icon,
  });
}

const List<RankTier> kRankTiers = [
  RankTier(name: 'Rookie Defender', minXp: 0, color: Color(0xFF94A3B8), icon: Icons.shield_outlined),
  RankTier(name: 'Bronze Guardian', minXp: 100, color: Color(0xFFCD7F32), icon: Icons.shield_rounded),
  RankTier(name: 'Silver Guardian', minXp: 250, color: Color(0xFFC0C0C0), icon: Icons.verified_user_outlined),
  RankTier(name: 'Gold Guardian', minXp: 450, color: Color(0xFFFFC107), icon: Icons.verified_user_rounded),
  RankTier(name: 'Platinum Defender', minXp: 700, color: Color(0xFF00C8FF), icon: Icons.security_rounded),
  RankTier(name: 'Diamond Protector', minXp: 1000, color: Color(0xFF9B5CFF), icon: Icons.diamond_rounded),
  RankTier(name: 'Elite Cyber Guardian', minXp: 1400, color: Color(0xFF00F0A0), icon: Icons.military_tech_rounded),
  RankTier(name: 'Legendary Guardian', minXp: 2000, color: Color(0xFFD5FF63), icon: Icons.workspace_premium_rounded),
];

enum GuardianTheme { emerald, cyberBlue, purple, alertOrange }

extension GuardianThemeX on GuardianTheme {
  String get label {
    switch (this) {
      case GuardianTheme.emerald:
        return 'Emerald';
      case GuardianTheme.cyberBlue:
        return 'Cyber Blue';
      case GuardianTheme.purple:
        return 'Purple';
      case GuardianTheme.alertOrange:
        return 'Orange';
    }
  }

  Color get accent {
    switch (this) {
      case GuardianTheme.emerald:
        return const Color(0xFF00F0A0);
      case GuardianTheme.cyberBlue:
        return const Color(0xFF00C8FF);
      case GuardianTheme.purple:
        return const Color(0xFF9B5CFF);
      case GuardianTheme.alertOrange:
        return const Color(0xFFFF8A26);
    }
  }
}

class GamingMission {
  final String id;
  final String title;
  final String description;
  final int xpReward;
  final bool isWeekly;
  final String route;
  final IconData icon;

  const GamingMission({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.isWeekly,
    required this.route,
    required this.icon,
  });
}

const List<GamingMission> kMissions = [
  GamingMission(
    id: 'daily_scan',
    title: 'Complete a Privacy Scan',
    description: 'Run the PMT + App Context questionnaire and view your AI prediction.',
    xpReward: 60,
    isWeekly: false,
    route: '/assessment/intro',
    icon: Icons.radar_rounded,
  ),
  GamingMission(
    id: 'daily_camera',
    title: 'Review Camera Permissions',
    description: 'Inspect Camera Access status inside the Device Privacy Hub.',
    xpReward: 40,
    isWeekly: false,
    route: '/device-privacy/camera',
    icon: Icons.camera_alt_rounded,
  ),
  GamingMission(
    id: 'daily_location',
    title: 'Check Location Radar',
    description: 'Understand while-in-use location controls and test radar check.',
    xpReward: 40,
    isWeekly: false,
    route: '/device-privacy/location',
    icon: Icons.my_location_rounded,
  ),
  GamingMission(
    id: 'daily_mic',
    title: 'Inspect Microphone Controls',
    description: 'Review microphone permission status and test audio check.',
    xpReward: 40,
    isWeekly: false,
    route: '/device-privacy/microphone',
    icon: Icons.mic_rounded,
  ),
  GamingMission(
    id: 'daily_lesson',
    title: 'Read a Privacy Lesson',
    description: 'Open the Privacy Learning Centre to study PMT & SHAP.',
    xpReward: 35,
    isWeekly: false,
    route: '/learn',
    icon: Icons.menu_book_rounded,
  ),
  GamingMission(
    id: 'weekly_models',
    title: 'Compare All 7 ML Models',
    description: 'Inspect ROC-AUC & metrics across all 7 models in AI Insights.',
    xpReward: 120,
    isWeekly: true,
    route: '/analytics',
    icon: Icons.auto_graph_rounded,
  ),
  GamingMission(
    id: 'weekly_history',
    title: 'Review Assessment History',
    description: 'Inspect past predictions and compare your privacy behavior.',
    xpReward: 90,
    isWeekly: true,
    route: '/history',
    icon: Icons.history_rounded,
  ),
];

class GamingAchievement {
  final String id;
  final String title;
  final String requirement;
  final int xpNeeded;
  final IconData icon;

  const GamingAchievement({
    required this.id,
    required this.title,
    required this.requirement,
    required this.xpNeeded,
    required this.icon,
  });
}

const List<GamingAchievement> kAchievements = [
  GamingAchievement(
    id: 'first_scan',
    title: 'First Privacy Assessment',
    requirement: 'Reach 50 XP from actual app activities',
    xpNeeded: 50,
    icon: Icons.rocket_launch_rounded,
  ),
  GamingAchievement(
    id: 'explorer',
    title: 'Privacy Explorer',
    requirement: 'Reach 120 XP by checking permissions & lessons',
    xpNeeded: 120,
    icon: Icons.explore_rounded,
  ),
  GamingAchievement(
    id: 'perm_expert',
    title: 'Permission Expert',
    requirement: 'Reach 220 XP across device modules',
    xpNeeded: 220,
    icon: Icons.admin_panel_settings_rounded,
  ),
  GamingAchievement(
    id: 'ai_master',
    title: 'AI Analysis Master',
    requirement: 'Reach 360 XP exploring 7 ML models & SHAP',
    xpNeeded: 360,
    icon: Icons.psychology_rounded,
  ),
  GamingAchievement(
    id: 'cyber_guardian',
    title: 'Cyber Guardian',
    requirement: 'Reach 550 XP defending your digital privacy',
    xpNeeded: 550,
    icon: Icons.shield_rounded,
  ),
  GamingAchievement(
    id: 'champion',
    title: 'Privacy Awareness Champion',
    requirement: 'Reach 800 XP',
    xpNeeded: 800,
    icon: Icons.emoji_events_rounded,
  ),
];

class GamingState {
  final int xp;
  final Set<String> claimedMissions;
  final GuardianTheme theme;
  final int savedMediaCount;

  const GamingState({
    this.xp = 0,
    this.claimedMissions = const {},
    this.theme = GuardianTheme.emerald,
    this.savedMediaCount = 0,
  });

  int get level => (xp ~/ 100) + 1;

  RankTier get rank {
    RankTier current = kRankTiers.first;
    for (final t in kRankTiers) {
      if (xp >= t.minXp) current = t;
    }
    return current;
  }

  RankTier? get nextRank {
    for (final t in kRankTiers) {
      if (t.minXp > xp) return t;
    }
    return null;
  }

  double get rankProgress {
    final next = nextRank;
    if (next == null) return 1.0;
    final span = next.minXp - rank.minXp;
    if (span <= 0) return 1.0;
    return ((xp - rank.minXp) / span).clamp(0.0, 1.0);
  }

  GamingState copyWith({
    int? xp,
    Set<String>? claimedMissions,
    GuardianTheme? theme,
    int? savedMediaCount,
  }) {
    return GamingState(
      xp: xp ?? this.xp,
      claimedMissions: claimedMissions ?? this.claimedMissions,
      theme: theme ?? this.theme,
      savedMediaCount: savedMediaCount ?? this.savedMediaCount,
    );
  }
}

class GamingNotifier extends StateNotifier<GamingState> {
  GamingNotifier() : super(const GamingState()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final xp = prefs.getInt('pg_xp') ?? 0;
    final claimed = (prefs.getStringList('pg_claimed_missions') ?? const []).toSet();
    final themeIdx = (prefs.getInt('pg_guardian_theme') ?? 0).clamp(0, GuardianTheme.values.length - 1);
    final photos = (prefs.getStringList('pg_saved_photos') ?? const []).length;
    final audio = (prefs.getStringList('pg_saved_audio') ?? const []).length;
    final locs = (prefs.getStringList('pg_saved_locations') ?? const []).length;
    state = GamingState(
      xp: xp,
      claimedMissions: claimed,
      theme: GuardianTheme.values[themeIdx],
      savedMediaCount: photos + audio + locs,
    );
  }

  Future<void> addXp(int amount) async {
    final next = state.xp + amount;
    state = state.copyWith(xp: next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('pg_xp', next);
  }

  Future<void> claimMission(GamingMission mission) async {
    if (state.claimedMissions.contains(mission.id)) return;
    final nextSet = {...state.claimedMissions, mission.id};
    final nextXp = state.xp + mission.xpReward;
    state = state.copyWith(xp: nextXp, claimedMissions: nextSet);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('pg_xp', nextXp);
    await prefs.setStringList('pg_claimed_missions', nextSet.toList());
  }

  Future<void> setTheme(GuardianTheme theme) async {
    state = state.copyWith(theme: theme);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('pg_guardian_theme', theme.index);
  }

  Future<void> refreshSavedCount() async {
    final prefs = await SharedPreferences.getInstance();
    final photos = (prefs.getStringList('pg_saved_photos') ?? const []).length;
    final audio = (prefs.getStringList('pg_saved_audio') ?? const []).length;
    final locs = (prefs.getStringList('pg_saved_locations') ?? const []).length;
    state = state.copyWith(savedMediaCount: photos + audio + locs);
  }
}

final gamingProvider = StateNotifierProvider<GamingNotifier, GamingState>(
  (ref) => GamingNotifier(),
);
