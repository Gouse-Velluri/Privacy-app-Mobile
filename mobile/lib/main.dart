import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/app_config.dart';
import 'core/motion/motion_config.dart';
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
          backgroundColor: AppColors.deepBlack,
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
                    style: const TextStyle(color: AppColors.metallicSilver),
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
        return _CyberBackdrop(child: child);
      },
    );
  }
}

class _CyberBackdrop extends ConsumerStatefulWidget {
  final Widget? child;
  const _CyberBackdrop({this.child});

  @override
  ConsumerState<_CyberBackdrop> createState() => _CyberBackdropState();
}

class _CyberBackdropState extends ConsumerState<_CyberBackdrop> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final motion = effectiveMotionConfig(context, ref);

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF090B10), Color(0xFF0D1119), Color(0xFF090B10)]
                  : const [Color(0xFFF4F7FB), Color(0xFFE8F5F1), Color(0xFFF3EEFF)],
            ),
          ),
        ),
        if (!motion.isReduced)
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                final t = _ctrl.value * 2 * math.pi;
                return Stack(
                  children: [
                    Positioned(
                      top: -70 + math.sin(t) * 20,
                      right: -50 + math.cos(t) * 18,
                      child: Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.electricEmerald.withValues(alpha: isDark ? 0.14 : 0.18),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -60 + math.cos(t) * 20,
                      left: -50 + math.sin(t) * 20,
                      child: Container(
                        width: 260,
                        height: 260,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.electricPurple.withValues(alpha: isDark ? 0.14 : 0.16),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        if (widget.child != null) widget.child!,
      ],
    );
  }
}
