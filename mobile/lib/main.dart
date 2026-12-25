import 'dart:math' as math;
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

class PrivacyGuardApp extends StatelessWidget {
  final String? configError;
  const PrivacyGuardApp({super.key, this.configError});

  @override
  Widget build(BuildContext context) {
    if (configError != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: Scaffold(
          backgroundColor: AppColors.primaryBg,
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
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
      builder: (context, child) {
        return _EnterpriseGlassBackdrop(child: child);
      },
    );
  }
}

class _EnterpriseGlassBackdrop extends StatefulWidget {
  final Widget? child;
  const _EnterpriseGlassBackdrop({this.child});

  @override
  State<_EnterpriseGlassBackdrop> createState() => _EnterpriseGlassBackdropState();
}

class _EnterpriseGlassBackdropState extends State<_EnterpriseGlassBackdrop> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE0F2FE), Color(0xFFF0F9FF), Color(0xFFFEF9C3)],
            ),
          ),
        ),
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) {
              final t = _ctrl.value * 2 * math.pi;
              return Stack(
                children: [
                  Positioned(
                    top: -60 + math.sin(t) * 24,
                    right: -40 + math.cos(t) * 20,
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.25),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -50 + math.cos(t) * 22,
                    left: -40 + math.sin(t) * 22,
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFACC15).withValues(alpha: 0.24),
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
