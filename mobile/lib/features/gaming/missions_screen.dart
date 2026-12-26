import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/pg_widgets.dart';
import 'gaming_state.dart';

/// AAA Gaming Missions, Rank Progression, XP Bar & Achievements Screen
class MissionsScreen extends ConsumerWidget {
  const MissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gamingProvider);
    final notifier = ref.read(gamingProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: const CustomAppBar(title: 'Missions & Achievements', showBack: false),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          // Rank & XP Header Card
          PremiumGlassCard(
            glowColor: g.rank.color,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: g.rank.color.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                        border: Border.all(color: g.rank.color, width: 1.5),
                      ),
                      child: Icon(g.rank.icon, color: g.rank.color, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.rank.name.toUpperCase(),
                            style: TextStyle(
                              color: g.rank.color,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Level ${g.level} • ${g.xp} XP ${g.nextRank != null ? "(next: ${g.nextRank!.minXp} XP)" : "(MAX RANK)"}',
                            style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: g.rankProgress,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation<Color>(g.rank.color),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Rank uses an engagement points system based on completed app activities — it does not scientifically measure device security.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const Text(
            'DAILY MISSIONS',
            style: TextStyle(
              color: Color(0xFF00F0A0),
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          ...kMissions.where((m) => !m.isWeekly).map(
                (m) => _MissionCard(
                  mission: m,
                  claimed: g.claimedMissions.contains(m.id),
                  onOpen: () => context.push(m.route),
                  onClaim: () async {
                    HapticFeedback.mediumImpact();
                    await notifier.claimMission(m);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('+${m.xpReward} XP claimed for ${m.title}!')),
                      );
                    }
                  },
                ),
              ),

          const SizedBox(height: 16),
          const Text(
            'WEEKLY MISSIONS',
            style: TextStyle(
              color: Color(0xFF9B5CFF),
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          ...kMissions.where((m) => m.isWeekly).map(
                (m) => _MissionCard(
                  mission: m,
                  claimed: g.claimedMissions.contains(m.id),
                  onOpen: () => context.push(m.route),
                  onClaim: () async {
                    HapticFeedback.mediumImpact();
                    await notifier.claimMission(m);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('+${m.xpReward} XP claimed for ${m.title}!')),
                      );
                    }
                  },
                ),
              ),

          const SizedBox(height: 18),
          const Text(
            'ACHIEVEMENTS',
            style: TextStyle(
              color: Color(0xFFD5FF63),
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.35,
            ),
            itemCount: kAchievements.length,
            itemBuilder: (_, i) {
              final a = kAchievements[i];
              final unlocked = g.xp >= a.xpNeeded;
              final c = unlocked ? const Color(0xFFD5FF63) : AppColors.mutedSilver;
              return PremiumGlassCard(
                padding: const EdgeInsets.all(12),
                glowColor: unlocked ? const Color(0xFFD5FF63) : Colors.black,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(a.icon, color: c, size: 22),
                        PgBadge(text: unlocked ? 'UNLOCKED' : '${a.xpNeeded} XP', color: c),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      a.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: unlocked ? Colors.white : AppColors.mutedSilver,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: const AnimatedBottomNavigation(currentIndex: 3),
    );
  }
}

class _MissionCard extends StatelessWidget {
  final GamingMission mission;
  final bool claimed;
  final VoidCallback onOpen;
  final VoidCallback onClaim;

  const _MissionCard({
    required this.mission,
    required this.claimed,
    required this.onOpen,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final accent = mission.isWeekly ? const Color(0xFF9B5CFF) : const Color(0xFF00C8FF);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PremiumGlassCard(
        padding: const EdgeInsets.all(14),
        glowColor: claimed ? const Color(0xFF00F0A0) : accent,
        onTap: onOpen,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(mission.icon, color: accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mission.title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    mission.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            claimed
                ? const PgBadge(text: 'DONE', color: Color(0xFF00F0A0))
                : ElevatedButton(
                    onPressed: onClaim,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD5FF63),
                      foregroundColor: const Color(0xFF08090D),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      '+${mission.xpReward} XP',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
