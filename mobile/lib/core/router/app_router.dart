import 'package:go_router/go_router.dart';
import '../motion/motion_config.dart';
import '../../features/analytics/analytics_screen.dart';
import '../../features/assessment/assessment_screens.dart';
import '../../features/auth/auth_screens.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/device_privacy/device_privacy_screens.dart';
import '../../features/gaming/missions_screen.dart';
import '../../features/prediction/prediction_screens.dart';
import '../../features/settings/settings_screens.dart';
import '../../features/tracker/tracker_screens.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const SplashScreen())),
    GoRoute(path: '/onboarding', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const OnboardingScreen())),
    GoRoute(path: '/login', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const LoginScreen())),
    GoRoute(path: '/register', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const RegisterScreen())),
    GoRoute(path: '/consent', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const ConsentIntroScreen())),
    GoRoute(path: '/dashboard', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const HomeDashboardScreen())),
    GoRoute(path: '/assessment/intro', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const AssessmentIntroScreen())),
    GoRoute(path: '/assessment/pmt', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const PmtQuestionnaireScreen())),
    GoRoute(path: '/assessment/context', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const AppContextQuestionnaireScreen())),
    GoRoute(path: '/assessment/review', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const AssessmentReviewScreen())),
    GoRoute(path: '/assessment/loading', pageBuilder: (_, state) => morphingTransitionPage(key: state.pageKey, child: const PredictionLoadingScreen())),
    GoRoute(path: '/prediction/result', pageBuilder: (_, state) => scaleRevealPage(key: state.pageKey, child: const PredictionResultScreen())),
    GoRoute(path: '/prediction/shap', pageBuilder: (_, state) => scaleRevealPage(key: state.pageKey, child: const ExplainableAiDashboardScreen())),
    GoRoute(path: '/recommendations', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const PersonalizedRecommendationsScreen())),
    GoRoute(path: '/checklist', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const PrivacyChecklistScreen())),
    GoRoute(path: '/app-checklist', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const AppPrivacyChecklistScreen())),
    GoRoute(path: '/learn', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const PrivacyLearningCentreScreen())),
    GoRoute(path: '/progress', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const PrivacyProgressTrackerScreen())),
    GoRoute(path: '/history', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const AssessmentHistoryScreen())),
    GoRoute(path: '/analytics', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const AnalyticsDashboardScreen())),
    GoRoute(path: '/compare', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const AssessmentComparisonScreen())),
    GoRoute(
      path: '/report/:id',
      pageBuilder: (_, state) => buildPgPage(
        key: state.pageKey,
        child: PdfReportScreen(predictionId: state.pathParameters['id']!),
      ),
    ),
    GoRoute(path: '/profile', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const UserProfileScreen())),
    GoRoute(path: '/settings/consent', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const ConsentManagementScreen())),
    GoRoute(path: '/settings/notifications', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const NotificationSettingsScreen())),
    GoRoute(path: '/settings/deletion', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const AccountDeletionScreen())),
    GoRoute(path: '/settings/help', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const HelpSupportScreen())),
    GoRoute(path: '/settings/about', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const AboutAppScreen())),
    GoRoute(path: '/device-privacy', pageBuilder: (_, state) => liquidTransitionPage(key: state.pageKey, child: const DevicePrivacyDashboardScreen())),
    GoRoute(path: '/device-privacy/camera', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const CameraAccessScreen())),
    GoRoute(path: '/device-privacy/location', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const LocationAccessScreen())),
    GoRoute(path: '/device-privacy/microphone', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const MicrophoneAccessScreen())),
    GoRoute(path: '/missions', pageBuilder: (_, state) => buildPgPage(key: state.pageKey, child: const MissionsScreen())),
  ],
);
