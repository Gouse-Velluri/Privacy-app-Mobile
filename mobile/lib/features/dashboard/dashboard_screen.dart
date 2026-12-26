import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/motion/motion_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/animated_shield.dart';
import '../../core/widgets/cyber_3d_visuals.dart';
import '../../core/widgets/pg_widgets.dart';
import '../device_privacy/privacy_live_island.dart';
import '../providers/app_providers.dart';

/// 6. User Home Dashboard Screen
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
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final flow = ref.watch(assessmentProvider);
    final motion = effectiveMotionConfig(context, ref);
    final name = auth.user?['display_name'] ?? 'Privacy Explorer';
    final completedRecs = flow.recommendations.where((r) => r['is_completed'] == true).length;
    final totalRecs = flow.recommendations.length;
    final actionPct = totalRecs > 0 ? completedRecs / totalRecs : 0.0;

    final initials = name.trim().isNotEmpty
        ? name.trim().split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase()
        : 'PG';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.electricLavender,
          backgroundColor: Colors.white,
          onRefresh: _refresh,
          child: ListView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: AppColors.lavenderGradient,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(initials,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Good day!', style: TextStyle(color: AppColors.mutedSilver, fontSize: 12)),
                          Text(name,
                              style: const TextStyle(
                                  color: AppColors.primaryText, fontSize: 17, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ],
                  ),
                  AnimatedNotificationBadge(
                    count: totalRecs - completedRecs,
                    child: NeonIconButton(
                      icon: Icons.notifications_outlined,
                      tooltip: 'Notifications',
                      onPressed: () => context.push('/settings/notifications'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const PrivacyLiveIsland(),
              const SizedBox(height: 16),
              PgStaggerIn(
                index: 0,
                child: TiltCard3D(
                  child: GlowPulse(
                    color: AppColors.electricEmerald,
                    child: PgCard(
                      selected: true,
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const PgBadge(text: 'PMT + APP CONTEXT AI'),
                                const SizedBox(height: 10),
                                const Text(
                                  'Start New Privacy Assessment',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primaryText),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Predict privacy-protection behavior and inspect exact SHAP feature drivers.',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          AnimatedShield(size: 72, animate: motion.allowContinuousFloat),
                        ],
                      ),
                      const SizedBox(height: 16),
                      PgPrimaryButton(
                        label: 'Begin Assessment',
                        icon: Icons.play_arrow_rounded,
                        onPressed: () => context.push('/assessment/intro'),
                      ),
                    ],
                  ),
                ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: PgCard(
                    onTap: () => context.go('/history'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.history_rounded, color: AppColors.electricLavender),
                        const SizedBox(height: 8),
                        TweenAnimationBuilder<int>(
                          tween: IntTween(begin: 0, end: flow.history.length),
                          duration: motion.transitionDuration,
                          builder: (_, val, __) => Text('$val', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        ),
                        const Text('Assessments', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PgCard(
                    onTap: () => context.push('/progress'),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle_outline, color: AppColors.success),
                            const SizedBox(height: 8),
                            Text('$completedRecs/$totalRecs',
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            const Text('Actions Done', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        CircularProgressWidget(
                          progress: actionPct,
                          size: 48,
                          color: AppColors.electricEmerald,
                          center: Text(
                            '${(actionPct * 100).round()}%',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _QuickTile(
              icon: Icons.sensors_rounded,
              title: 'Device Privacy Hub',
              subtitle: 'Camera, Location & Microphone permissions',
              onTap: () => context.push('/device-privacy'),
            ),
            const SizedBox(height: 10),
            _QuickTile(
              icon: Icons.checklist_rounded,
              title: 'Privacy Action & App Checklists',
              subtitle: 'Track self-reported privacy improvements',
              onTap: () => context.go('/checklist'),
            ),
            const SizedBox(height: 10),
            _QuickTile(
              icon: Icons.menu_book_rounded,
              title: 'Privacy Learning Centre',
              subtitle: 'Understand PMT, permissions, and SHAP',
              onTap: () => context.push('/learn'),
            ),
              const SizedBox(height: 10),
              _QuickTile(
                icon: Icons.analytics_outlined,
                title: 'AI Analytics & 7-Model Lab',
                subtitle: 'Model metrics, ROC-AUC & PMT radar chart',
                onTap: () => context.push('/analytics'),
              ),
              const SizedBox(height: 10),
              _QuickTile(
                icon: Icons.compare_arrows_rounded,
              title: 'Compare Assessments',
              subtitle: 'Previous vs current behavior scores',
              onTap: () => context.push('/compare'),
            ),
          ],
        ),
      ),
      ),
      bottomNavigationBar: const PgBottomNav(currentIndex: 0),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PgCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.lightLavender, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryText)),
                Text(subtitle, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.mutedSilver),
        ],
      ),
    );
  }
}
