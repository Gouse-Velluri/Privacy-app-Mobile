import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/motion/motion_config.dart';
import '../../core/notifications/assessment_reminder_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/pg_widgets.dart';
import '../device_privacy/permission_state.dart';
import '../providers/app_providers.dart';

/// 22. Notification Settings Screen — Sky Blue / Royal Blue / White / Navy
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends ConsumerState<NotificationSettingsScreen> {
  bool _weekly = false;
  bool _nudges = false;
  bool _loading = true;
  PermissionStatus _osStatus = PermissionStatus.denied;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    try {
      final os = kIsWeb ? PermissionStatus.granted : await Permission.notification.status;
      final res = await ref.read(apiClientProvider).dio.get('/auth/me');
      final notifs = Map<String, dynamic>.from(res.data['notifications'] ?? {});
      if (mounted) {
        setState(() {
          _osStatus = os;
          _weekly = notifs['weekly_reminder_enabled'] == true;
          _nudges = notifs['recommendation_nudges_enabled'] == true;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _togglePushConsent(bool enable) async {
    final consent = ref.read(authProvider).consent ?? {};
    if (enable && !kIsWeb) {
      final perm = await ref
          .read(devicePermissionsProvider.notifier)
          .requestPermission(Permission.notification, 'Notification');
      if (mounted) setState(() => _osStatus = perm);
      if (!perm.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                perm.isPermanentlyDenied
                    ? 'Notifications are blocked in Android Settings. Please enable them there.'
                    : 'Android notification permission is required to receive alerts.',
              ),
              action: perm.isPermanentlyDenied
                  ? SnackBarAction(label: 'Settings', onPressed: openAppSettings)
                  : null,
            ),
          );
        }
        return;
      }
    }

    final ok = await ref.read(authProvider.notifier).updateConsent(
          assessmentConsented: consent['assessment_collection_consented'] == true,
          mlConsented: consent['ml_processing_consented'] == true,
          researchSharing: consent['research_anonymized_sharing'] == true,
          pushConsented: enable,
        );
    if (!enable && ok) {
      try {
        await ref.read(apiClientProvider).dio.patch('/auth/me', data: {
          'notifications': {'weekly_reminder_enabled': false, 'recommendation_nudges_enabled': false}
        });
      } catch (_) {}
      if (mounted) {
        setState(() {
          _weekly = false;
          _nudges = false;
        });
      }
    }
  }

  Future<void> _updatePref(String key, bool value) async {
    final pushConsented = ref.read(authProvider).consent?['push_notifications_consented'] == true;
    if (!pushConsented) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enable Push Notification Consent above first.')),
        );
      }
      return;
    }
    try {
      await ref.read(apiClientProvider).dio.patch('/auth/me', data: {
        'notifications': {key: value}
      });
      if (mounted) {
        setState(() {
          if (key == 'weekly_reminder_enabled') _weekly = value;
          if (key == 'recommendation_nudges_enabled') _nudges = value;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification preference saved.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to update notification setting.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pushConsented = ref.watch(authProvider).consent?['push_notifications_consented'] == true;
    final osGranted = _osStatus.isGranted;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Notification Settings'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                PgCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('OS Permission Status', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          PgBadge(
                            text: osGranted ? 'ALLOWED' : (_osStatus.isPermanentlyDenied ? 'BLOCKED' : 'NOT GRANTED'),
                            color: osGranted ? AppColors.privacyGreen : AppColors.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Notifications are used only for weekly privacy review reminders and action nudges with your explicit consent.',
                        style: TextStyle(color: AppColors.mistGrey, fontSize: 12),
                      ),
                      if (_osStatus.isPermanentlyDenied) ...[
                        const SizedBox(height: 10),
                        PgSecondaryButton(
                          label: 'Open Android App Settings',
                          icon: Icons.settings_rounded,
                          onPressed: openAppSettings,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                PgCard(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Push Notification Consent', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Grants consent & requests Android 13+ notification permission.'),
                        value: pushConsented,
                        activeThumbColor: AppColors.royalBlue,
                        onChanged: _togglePushConsent,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Weekly Privacy Review Reminder'),
                        subtitle: Text(
                          pushConsented
                              ? 'Receive a weekly reminder to review your privacy actions.'
                              : 'Enable Push Notification Consent above to unlock.',
                        ),
                        value: _weekly,
                        activeThumbColor: AppColors.royalBlue,
                        onChanged: pushConsented ? (v) => _updatePref('weekly_reminder_enabled', v) : null,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Recommendation Nudges'),
                        subtitle: Text(
                          pushConsented
                              ? 'Get helpful reminders for pending privacy recommendations.'
                              : 'Enable Push Notification Consent above to unlock.',
                        ),
                        value: _nudges,
                        activeThumbColor: AppColors.royalBlue,
                        onChanged: pushConsented ? (v) => _updatePref('recommendation_nudges_enabled', v) : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                PgCard(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        title: const Text('5-Minute Assessment Reminder — Test Mode',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text(
                          'Issues a reminder every 5 minutes while active. (Android OS does not guarantee 5-minute background intervals without FCM server push.)',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: ref.watch(assessmentReminderProvider),
                        activeThumbColor: AppColors.royalBlue,
                        onChanged: (v) async {
                          final ok = await ref.read(assessmentReminderProvider.notifier).setEnabled(v);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please allow Android notification permission first.')),
                            );
                          }
                        },
                      ),
                      if (ref.watch(assessmentReminderProvider))
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: PgSecondaryButton(
                            label: 'Trigger Test Reminder Now',
                            icon: Icons.notifications_active_outlined,
                            onPressed: () => ref.read(assessmentReminderProvider.notifier).triggerTestNow(),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

/// 23. User Profile Screen (+ 28. Logout trigger)
class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final motionMode = ref.watch(motionModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          PgCard(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.electricLavender,
                child: Icon(Icons.person, color: Colors.white),
              ),
              title: Text(user?['display_name'] ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(user?['email'] ?? ''),
            ),
          ),
          const SizedBox(height: 16),
          PgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Appearance Theme', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.royalBlue)),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_rounded, size: 15), label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_rounded, size: 15), label: Text('Dark')),
                    ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto_rounded, size: 15), label: Text('System')),
                  ],
                  selected: {ref.watch(themeModeProvider)},
                  onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).setMode(s.first),
                ),
                const SizedBox(height: 14),
                const Text('Animation Performance Mode', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.electricPurple)),
                const SizedBox(height: 8),
                SegmentedButton<MotionPerformanceMode>(
                  segments: const [
                    ButtonSegment(value: MotionPerformanceMode.high, label: Text('High')),
                    ButtonSegment(value: MotionPerformanceMode.balanced, label: Text('Balanced')),
                    ButtonSegment(value: MotionPerformanceMode.powerSaving, label: Text('Saver')),
                  ],
                  selected: {motionMode},
                  onSelectionChanged: (s) => ref.read(motionModeProvider.notifier).setMode(s.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.sensors_rounded, color: AppColors.electricEmerald),
            title: const Text('Device Privacy Hub (Camera / Mic / Location)'),
            onTap: () => context.push('/device-privacy'),
          ),
          ListTile(
            leading: const Icon(Icons.verified_user_outlined, color: AppColors.lightLavender),
            title: const Text('Consent Management'),
            onTap: () => context.push('/settings/consent'),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined, color: AppColors.lightLavender),
            title: const Text('Notification Settings'),
            onTap: () => context.push('/settings/notifications'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever_outlined, color: AppColors.error),
            title: const Text('Data Export & Account Deletion'),
            onTap: () => context.push('/settings/deletion'),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline, color: AppColors.metallicSilver),
            title: const Text('Help & Support'),
            onTap: () => context.push('/settings/help'),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppColors.metallicSilver),
            title: const Text('About PrivacyGuard AI'),
            onTap: () => context.push('/settings/about'),
          ),
          const SizedBox(height: 24),
          PgSecondaryButton(
            label: 'Logout',
            icon: Icons.logout,
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      bottomNavigationBar: const PgBottomNav(currentIndex: 4),
    );
  }
}

/// 24. Consent Management Screen
class ConsentManagementScreen extends ConsumerWidget {
  const ConsentManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(authProvider).consent ?? {};
    bool assessment = consent['assessment_collection_consented'] == true;
    bool ml = consent['ml_processing_consented'] == true;
    bool research = consent['research_anonymized_sharing'] == true;
    bool push = consent['push_notifications_consented'] == true;

    return Scaffold(
      appBar: AppBar(title: const Text('Consent Management')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SwitchListTile(
            title: const Text('Assessment Collection'),
            value: assessment,
            activeColor: AppColors.electricLavender,
            onChanged: (v) => ref.read(authProvider.notifier).updateConsent(
                  assessmentConsented: v,
                  mlConsented: ml,
                  researchSharing: research,
                  pushConsented: push,
                ),
          ),
          SwitchListTile(
            title: const Text('ML Processing & SHAP'),
            value: ml,
            activeColor: AppColors.electricLavender,
            onChanged: (v) => ref.read(authProvider.notifier).updateConsent(
                  assessmentConsented: assessment,
                  mlConsented: v,
                  researchSharing: research,
                  pushConsented: push,
                ),
          ),
          SwitchListTile(
            title: const Text('Anonymized Research Sharing'),
            value: research,
            activeColor: AppColors.electricLavender,
            onChanged: (v) => ref.read(authProvider.notifier).updateConsent(
                  assessmentConsented: assessment,
                  mlConsented: ml,
                  researchSharing: v,
                  pushConsented: push,
                ),
          ),
          SwitchListTile(
            title: const Text('Push Notifications'),
            subtitle: const Text('Requests Android notification permission & enables reminders.'),
            value: push,
            activeThumbColor: AppColors.royalBlue,
            onChanged: (v) async {
              if (v && !kIsWeb) {
                final perm = await ref
                    .read(devicePermissionsProvider.notifier)
                    .requestPermission(Permission.notification, 'Notification');
                if (!perm.isGranted) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Please allow notifications in Android settings.'),
                        action: perm.isPermanentlyDenied
                            ? SnackBarAction(label: 'Settings', onPressed: openAppSettings)
                            : null,
                      ),
                    );
                  }
                  return;
                }
              }
              final ok = await ref.read(authProvider.notifier).updateConsent(
                    assessmentConsented: assessment,
                    mlConsented: ml,
                    researchSharing: research,
                    pushConsented: v,
                  );
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(v ? 'Push Notification Consent enabled.' : 'Push Notification Consent disabled.')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

/// 25. Account Deletion & Data Export Screen
class AccountDeletionScreen extends ConsumerWidget {
  const AccountDeletionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Export & Deletion')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PgCard(
              child: const Text(
                'You have full control over your research data. Export a JSON copy of your profile, '
                'assessments, predictions, and consent records, or permanently delete your account.',
              ),
            ),
            const SizedBox(height: 20),
            PgSecondaryButton(
              label: 'Export My Data (JSON)',
              icon: Icons.download_outlined,
              onPressed: () async {
                final res = await ref.read(apiClientProvider).dio.post('/privacy/export');
                if (context.mounted) {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Exported Data Preview'),
                      content: SingleChildScrollView(child: Text(const JsonEncoder.withIndent('  ').convert(res.data))),
                      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () async {
                await ref.read(apiClientProvider).dio.delete('/privacy/account');
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
              child: const Text('Permanently Delete My Account'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 26. Help & Support Screen
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          PgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Frequently Asked Questions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.lightLavender)),
                SizedBox(height: 10),
                Text('Q: Does PrivacyGuard AI scan my other apps?\nA: No. All app-context factors are entered manually by you.\n'),
                Text('Q: Are SHAP values causal proof?\nA: No. SHAP explains how the ML model weighted your inputs relative to its training baseline.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 27. About Application Screen
class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About PrivacyGuard AI')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Image.asset('assets/animations/privacyguard_logo.gif', height: 90),
            const SizedBox(height: 16),
            const Text('PrivacyGuard AI v1.0.0', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Built on empirical research: "Predicting Users\' Privacy Protection Behavior in Mobile Applications: '
              'An Empirical Study Using Machine Learning and Explainable AI."',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
