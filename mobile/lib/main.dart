import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/app_config.dart';
import 'core/motion/motion_config.dart';
import 'core/notifications/global_dynamic_island.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/liquid_water_effects.dart';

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
        theme: AppTheme.lightTheme,
        home: Scaffold(
          backgroundColor: AppColors.softWhite,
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
                    style: TextStyle(color: AppColors.navy, fontSize: 20, fontWeight: FontWeight.bold),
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
      title: 'PRIVACY AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
      builder: (context, child) {
        return _LiquidWaterShell(child: child);
      },
    );
  }
}

class _LiquidWaterShell extends ConsumerStatefulWidget {
  final Widget? child;
  const _LiquidWaterShell({this.child});

  @override
  ConsumerState<_LiquidWaterShell> createState() => _LiquidWaterShellState();
}

class _LiquidWaterShellState extends ConsumerState<_LiquidWaterShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waterCtrl;

  @override
  void initState() {
    super.initState();
    _waterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _waterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduced = MotionAccessibility.isReduced(context, ref);
    final mq = MediaQuery.of(context);

    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _waterCtrl,
              builder: (_, __) => CustomPaint(
                painter: LiquidBackgroundPainter(
                  reduced ? 0.25 : _waterCtrl.value,
                  isDark: isDark,
                ),
              ),
            ),
          ),
        ),
        // Non-overlapping top Dynamic Island bar respecting OnePlus 13R display cutout
        Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: mq.padding.top > 0 ? mq.padding.top + 4 : 8,
                bottom: 6,
                left: 16,
                right: 16,
              ),
              child: const Center(child: GlobalDynamicIslandOverlay()),
            ),
            if (widget.child != null)
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: widget.child!,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
