import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/notifications/live_notification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/liquid_glass_sphere.dart';
import '../../core/widgets/liquid_glass_surface.dart';
import '../../core/widgets/pg_widgets.dart';
import '../providers/app_providers.dart';

/// Pure iOS-Inspired Liquid Glass Enterprise Home Dashboard (No 3D models / No gaming HUD)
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
    final notifState = ref.watch(liveNotificationProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final name = auth.user?['display_name'] ?? 'Privacy Explorer';
    final completedRecs = flow.recommendations.where((r) => r['is_completed'] == true).length;
    final totalRecs = flow.recommendations.length;
    final actionPct = totalRecs > 0 ? completedRecs / totalRecs : 0.0;
    final latest = flow.history.isNotEmpty ? flow.history.first : null;
    final initials = name.trim().isNotEmpty
        ? name.trim().split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase()
        : 'PA';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.privacyGreen,
          onRefresh: _refresh,
          child: ListView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
            children: [
              // 1. Clean iOS Header Greeting
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.go('/profile'),
                        child: LiquidGlassContainer(
                          padding: EdgeInsets.zero,
                          borderRadius: 22,
                          blurSigma: 14,
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: Text(
                                initials,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: isDark ? Colors.white : const Color(0xFF20232A),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back,',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.mistGrey : const Color(0xFF858B95),
                            ),
                          ),
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                              color: isDark ? Colors.white : const Color(0xFF20232A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  AnimatedNotificationBadge(
                    count: notifState.unreadCount,
                    child: GestureDetector(
                      onTap: () => _openNotificationCentre(context, ref),
                      child: const LiquidGlassIconBadge(icon: Icons.notifications_none_rounded, size: 42),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 2. Hero Privacy Assessment Frosted Blue-White Card
              PgStaggerIn(
                index: 0,
                child: LiquidGlassContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const PgBadge(
                                  text: 'PMT + 7 ML MODELS + SHAP',
                                  color: AppColors.privacyGreen,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Privacy Behavior Assessment',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                    color: isDark ? Colors.white : const Color(0xFF20232A),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Evaluate your mobile privacy posture using Protection Motivation Theory and inspect exact SHAP drivers.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.4,
                                    color: isDark ? AppColors.mistGrey : const Color(0xFF858B95),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          const LiquidGlassSphere(size: 76, showShield: true),
                        ],
                      ),
                      const SizedBox(height: 16),
                      LiquidGlassButton(
                        label: 'Start Privacy Assessment',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () => context.push('/assessment/intro'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 4. Compact Summary Metrics Row
              PgStaggerIn(
                index: 1,
                child: Row(
                  children: [
                    Expanded(
                      child: AnimatedStatCard(
                        label: 'Assessments',
                        value: flow.history.length,
                        icon: Icons.history_rounded,
                        color: AppColors.accentBlue,
                        onTap: () => context.go('/history'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PremiumGlassCard(
                        onTap: () => context.push('/progress'),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle_outline_rounded, color: AppColors.privacyGreen, size: 20),
                                const SizedBox(height: 10),
                                Text(
                                  '$completedRecs/$totalRecs',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? Colors.white : const Color(0xFF20232A),
                                  ),
                                ),
                                const Text('Actions Done', style: TextStyle(color: AppColors.mutedSilver, fontSize: 12)),
                              ],
                            ),
                            CircularProgressWidget(
                              progress: actionPct,
                              size: 46,
                              color: AppColors.privacyGreen,
                              center: Text(
                                '${(actionPct * 100).round()}%',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (latest != null) ...[
                const SizedBox(height: 14),
                PgStaggerIn(
                  index: 2,
                  child: PremiumGlassCard(
                    onTap: () => context.go('/history'),
                    child: Row(
                      children: [
                        const LiquidGlassIconBadge(icon: Icons.verified_user_outlined, size: 42),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Latest Evaluated App', style: TextStyle(color: AppColors.mutedSilver, fontSize: 11.5)),
                              Text(
                                '${latest['app_name_label'] ?? 'App'} (${latest['app_category'] ?? ''})',
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.mutedSilver),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // 5. Enterprise Quick Actions
              PgStaggerIn(
                index: 3,
                child: Column(
                  children: [
                    _QuickGlassRow(
                      icon: Icons.sensors_rounded,
                      title: 'Device Permission Center',
                      subtitle: 'Camera, Location & Microphone permissions',
                      onTap: () => context.push('/device-privacy'),
                    ),
                    const SizedBox(height: 10),
                    _QuickGlassRow(
                      icon: Icons.analytics_outlined,
                      title: 'AI Insights & 7-Model Lab',
                      subtitle: 'Compare all 7 algorithms & PMT radar chart',
                      onTap: () => context.go('/analytics'),
                    ),
                    const SizedBox(height: 10),
                    _QuickGlassRow(
                      icon: Icons.checklist_rounded,
                      title: 'Privacy Action & App Checklists',
                      subtitle: 'Track self-reported privacy improvements',
                      onTap: () => context.push('/checklist'),
                    ),
                    const SizedBox(height: 10),
                    _QuickGlassRow(
                      icon: Icons.menu_book_outlined,
                      title: 'Privacy Learning Centre',
                      subtitle: 'Understand PMT constructs, permissions & SHAP',
                      onTap: () => context.push('/learn'),
                    ),
                    const SizedBox(height: 10),
                    _QuickGlassRow(
                      icon: Icons.compare_arrows_rounded,
                      title: 'Compare Assessments',
                      subtitle: 'Previous vs current behavior scores',
                      onTap: () => context.push('/compare'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AnimatedBottomNavigation(currentIndex: 0),
    );
  }

  void _openNotificationCentre(BuildContext context, WidgetRef ref) {
    PremiumBottomSheet.show(
      context: context,
      child: Consumer(
        builder: (ctx, sheetRef, _) {
          final live = sheetRef.watch(liveNotificationProvider);
          final notifier = sheetRef.read(liveNotificationProvider.notifier);
          return SizedBox(
            height: 380,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Notifications (${live.unreadCount} unread)',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    Row(
                      children: [
                        if (live.unreadCount > 0)
                          TextButton(
                            onPressed: notifier.markAllRead,
                            child: const Text('Mark All Read'),
                          ),
                        IconButton(
                          icon: const Icon(Icons.settings_outlined, size: 20),
                          onPressed: () {
                            Navigator.pop(ctx);
                            context.push('/settings/notifications');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 1),
                const SizedBox(height: 8),
                Expanded(
                  child: live.history.isEmpty
                      ? const Center(
                          child: Text(
                            'No notifications yet.',
                            style: TextStyle(color: AppColors.mutedSilver),
                          ),
                        )
                      : ListView.separated(
                          itemCount: live.history.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final item = live.history[i];
                            return Dismissible(
                              key: ValueKey(item.id),
                              onDismissed: (_) => notifier.dismiss(item.id),
                              child: ListTile(
                                dense: true,
                                tileColor: item.read
                                    ? Colors.transparent
                                    : AppColors.royalBlue.withValues(alpha: 0.08),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                leading: Icon(
                                  item.read ? Icons.mark_email_read_outlined : Icons.circle,
                                  size: item.read ? 18 : 10,
                                  color: item.read ? AppColors.mutedSilver : AppColors.royalBlue,
                                ),
                                title: Text(
                                  item.title,
                                  style: TextStyle(
                                    fontWeight: item.read ? FontWeight.w500 : FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                                subtitle: Text(item.detail, style: const TextStyle(fontSize: 12)),
                                onTap: () => notifier.markRead(item.id),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickGlassRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickGlassRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: onTap,
      child: Row(
        children: [
          LiquidGlassIconBadge(icon: icon, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.mutedSilver),
        ],
      ),
    );
  }
}
