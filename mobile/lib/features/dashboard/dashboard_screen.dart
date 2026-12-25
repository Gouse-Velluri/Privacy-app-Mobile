import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/motion/motion_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/animated_shield.dart';
import '../../core/widgets/pg_widgets.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: BrandIntroAnimation(reducedMotion: motion.isReduced),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: AppColors.metallicSilver),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.electricLavender,
        backgroundColor: AppColors.cardBg,
        onRefresh: _refresh,
        child: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.all(20),
          children: [
            Text('Hello, $name', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            const Text('Evaluate your mobile privacy posture with Explainable AI.'),
            const SizedBox(height: 20),
            PgCard(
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
                        AnimatedProgressRing(
                          progress: actionPct,
                          size: 46,
                          color: AppColors.success,
                          centerLabel: '${(actionPct * 100).round()}%',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
              icon: Icons.compare_arrows_rounded,
              title: 'Compare Assessments',
              subtitle: 'Previous vs current behavior scores',
              onTap: () => context.push('/compare'),
            ),
          ],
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
