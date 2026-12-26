import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? configError;
  try {
    AppConfig.validate();
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabasePublishableKey,
    );
  } catch (e) {
    configError = e.toString();
  }
  runApp(ProviderScope(child: PrivacyGuardApp(configError: configError)));
}

class PrivacyGuardApp extends ConsumerWidget {
  final String? configError;
  const PrivacyGuardApp({super.key, this.configError});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    if (configError != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: Scaffold(
          backgroundColor: AppColors.deepCharcoal,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: AppColors.error, size: 52),
                  const SizedBox(height: 16),
                  const Text(
                    'App Configuration Error',
                    style: TextStyle(color: AppColors.primaryText, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    configError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.mistGrey),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return MaterialApp.router(
      title: 'PrivacyGuard AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
      builder: (context, child) {
        return _LiquidGlassBackdrop(child: child);
      },
    );
  }
}

/// Refined Apple-inspired architectural studio backdrop (zero neon / zero glare).
class _LiquidGlassBackdrop extends StatelessWidget {
  final Widget? child;
  const _LiquidGlassBackdrop({this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF1A1D24), Color(0xFF14161B), Color(0xFF1C2028)]
                  : const [Color(0xFFF7F8FA), Color(0xFFEEF3FA), Color(0xFFF3EFF9)],
            ),
          ),
        ),
        // Subtle ambient architectural light reflection
        Positioned(
          top: -80,
          right: -60,
          child: IgnorePointer(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (isDark ? const Color(0xFF4A5365) : AppColors.softBlue)
                        .withValues(alpha: isDark ? 0.28 : 0.65),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -80,
          left: -60,
          child: IgnorePointer(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (isDark ? const Color(0xFF3E4554) : AppColors.mutedLavender)
                        .withValues(alpha: isDark ? 0.22 : 0.65),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        if (child != null) child!,
      ],
    );
  }
}
