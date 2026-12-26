import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/motion/motion_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/cyber_3d_visuals.dart';
import '../../core/widgets/pg_widgets.dart';
import '../device_privacy/privacy_live_island.dart';
import '../gaming/cyber_guardian_3d.dart';
import '../gaming/gaming_state.dart';
import '../providers/app_providers.dart';

/// Free Fire-Inspired AAA 3D Cyber Guardian Gaming Lobby
class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_refresh);
  }

  Future<void> _refresh() async {
    await Future.wait([
      ref.read(assessmentProvider.notifier).loadHistory(),
      ref.read(assessmentProvider.notifier).loadRecommendations(),
      ref.read(gamingProvider.notifier).refreshSavedCount(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final flow = ref.watch(assessmentProvider);
    final g = ref.watch(gamingProvider);
    final gNotifier = ref.read(gamingProvider.notifier);

    final name = auth.user?['display_name'] ?? 'Cyber Guardian';
    final completedRecs = flow.recommendations.where((r) => r['is_completed'] == true).length;
    final totalRecs = flow.recommendations.length;
    final accent = g.theme.accent;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: RefreshIndicator(
          color: accent,
          backgroundColor: const Color(0xFF151922),
          onRefresh: _refresh,
          child: ListView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            children: [
              // 1. TOP GAMING HUD (Logo Avatar, Name, Level, XP, Notifications, Settings)
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go('/profile'),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: accent, width: 1.6),
                        color: const Color(0xFF151922),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/privacyguard_hero.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.shield, color: Color(0xFF00F0A0)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            PgBadge(text: 'LV.${g.level}', color: AppColors.softBlue),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              g.rank.name,
                              style: TextStyle(color: g.rank.color, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: g.rankProgress,
                                  minHeight: 5,
                                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedNotificationBadge(
                    count: (totalRecs - completedRecs).clamp(0, 99),
                    child: NeonIconButton(
                      icon: Icons.notifications_rounded,
                      color: const Color(0xFF00C8FF),
                      tooltip: 'Notifications',
                      onPressed: () => context.push('/settings/notifications'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  NeonIconButton(
                    icon: Icons.settings_rounded,
                    color: const Color(0xFF9B5CFF),
                    tooltip: 'Settings',
                    onPressed: () => context.go('/profile'),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 2. PRIVACY LIVE ISLAND
              const PrivacyLiveIsland(),
              const SizedBox(height: 12),

              // 3. CENTRAL 3D CYBER GUARDIAN LOBBY STAGE
              TiltCard3D(
                child: PremiumGlassCard(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  glowColor: accent,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          PgBadge(text: '7 ML MODELS ACTIVE', color: AppColors.privacyGreen),
                          Text(
                            'DRAG TO ROTATE 3D',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      CyberGuardian3D(
                        height: 220,
                        accentColor: accent,
                        onTap: () => context.push('/assessment/intro'),
                      ),
                      const SizedBox(height: 6),
                      // Armour Theme Customizer Strip
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: GuardianTheme.values.map((t) {
                          final selected = t == g.theme;
                          return ChoiceChip(
                            label: Text(
                              t.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: selected ? const Color(0xFF08090D) : Colors.white,
                              ),
                            ),
                            selected: selected,
                            selectedColor: t.accent,
                            backgroundColor: const Color(0xFF151922),
                            side: BorderSide(color: t.accent.withValues(alpha: 0.55)),
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              gNotifier.setTheme(t);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 4. PRIMARY GAMING CTA: START PRIVACY SCAN
              GlowPulse(
                color: accent,
                borderRadius: 14,
                child: AnimatedGradientButton(
                  label: 'START PRIVACY ASSESSMENT',
                  icon: Icons.radar_rounded,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF569E87), Color(0xFF3E7E6B)],
                  ),
                  onPressed: () => context.push('/assessment/intro'),
                ),
              ),
              const SizedBox(height: 14),

              // 5. SIDE-BY-SIDE TACTICAL PANELS (Left: Stats/Vault | Right: Missions/AI Lab)
              Row(
                children: [
                  Expanded(
                    child: PremiumGlassCard(
                      padding: const EdgeInsets.all(12),
                      glowColor: const Color(0xFF00C8FF),
                      onTap: () => context.push('/device-privacy'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(Icons.folder_special_rounded, color: Color(0xFF00C8FF), size: 20),
                              PgBadge(text: 'VAULT', color: Color(0xFF00C8FF)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${g.savedMediaCount} Saved',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          const Text(
                            'Photos • Audio • GPS',
                            style: TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PremiumGlassCard(
                      padding: const EdgeInsets.all(12),
                      glowColor: const Color(0xFFFF8A26),
                      onTap: () => context.go('/missions'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(Icons.emoji_events_rounded, color: Color(0xFFFF8A26), size: 20),
                              PgBadge(text: 'MISSIONS', color: Color(0xFFFF8A26)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${g.xp} XP',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${g.claimedMissions.length}/${kMissions.length} Claimed',
                            style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: PremiumGlassCard(
                      padding: const EdgeInsets.all(12),
                      glowColor: const Color(0xFF9B5CFF),
                      onTap: () => context.go('/analytics'),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.auto_graph_rounded, color: Color(0xFF9B5CFF), size: 20),
                          SizedBox(height: 6),
                          Text('7-Model AI Lab', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          Text('ROC-AUC & SHAP', style: TextStyle(color: AppColors.mutedSilver, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PremiumGlassCard(
                      padding: const EdgeInsets.all(12),
                      glowColor: const Color(0xFF00F0A0),
                      onTap: () => context.push('/history'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.history_rounded, color: Color(0xFF00F0A0), size: 20),
                          const SizedBox(height: 6),
                          Text('${flow.history.length} Scans',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          const Text('History & Compare',
                              style: TextStyle(color: AppColors.mutedSilver, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AnimatedBottomNavigation(currentIndex: 0),
    );
  }
}
