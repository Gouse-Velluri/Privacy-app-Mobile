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
        return Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFE0F2FE), // Sky Blue
                    Color(0xFFF0F9FF), // Light Sky
                    Color(0xFFFEF9C3), // Soft Lemon Yellow glow
                  ],
                ),
              ),
            ),
            if (child != null) child,
          ],
        );
      },
    );
  }
}
