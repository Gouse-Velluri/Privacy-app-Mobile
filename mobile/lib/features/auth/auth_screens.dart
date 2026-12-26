import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_config.dart';
import '../../core/motion/motion_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/animated_shield.dart';
import '../../core/widgets/liquid_glass_sphere.dart';
import '../../core/widgets/liquid_glass_surface.dart';
import '../../core/widgets/pg_widgets.dart';
import '../providers/app_providers.dart';

/// 1. Cinematic PRIVACY AI Liquid Glass Splash Screen
/// Timeline:
/// - 0-800ms: Glass sphere & inner shield scale in with 3D floating motion
/// - 800-1800ms: PRIVACY AI typography reveals with smooth letter spacing
/// - 1800-2600ms: Expanding liquid-glass wave ripple
/// - 2600ms+: Top Dynamic Island expands with real auth/session check status
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _seq;
  bool _islandExpanded = false;
  String _statusText = 'Initializing PRIVACY AI';

  @override
  void initState() {
    super.initState();
    _seq = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();
    _init();
  }

  @override
  void dispose() {
    _seq.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (mounted) {
      setState(() {
        _islandExpanded = true;
        _statusText = 'Checking secure session...';
      });
    }
    final restored = await ref.read(authProvider.notifier).tryRestoreSession();
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() => _statusText = restored ? 'Welcome back' : 'Ready');
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    if (restored) {
      final consent = ref.read(authProvider).consent;
      final hasConsent = (consent?['assessment_collection_consented'] == true) &&
          (consent?['ml_processing_consented'] == true);
      context.go(hasConsent ? '/dashboard' : '/consent');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final logoScale = CurvedAnimation(
      parent: _seq,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOutCubic),
    );
    final titleFade = CurvedAnimation(
      parent: _seq,
      curve: const Interval(0.28, 0.68, curve: Curves.easeOutCubic),
    );
    final waveProgress = CurvedAnimation(
      parent: _seq,
      curve: const Interval(0.60, 1.0, curve: Curves.easeOutCubic),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            // Expanding liquid-glass wave transition
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: waveProgress,
                  builder: (_, __) {
                    final v = waveProgress.value;
                    if (v <= 0.01) return const SizedBox.shrink();
                    return Center(
                      child: Container(
                        width: 140 + v * 520,
                        height: 140 + v * 520,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: (1 - v) * 0.35),
                            width: 1.8,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Main centered composition
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // In-app Dynamic Island Pill
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutBack,
                    padding: EdgeInsets.symmetric(
                      horizontal: _islandExpanded ? 18 : 14,
                      vertical: _islandExpanded ? 11 : 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF101216).withValues(alpha: 0.86),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 0.9,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.32),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.privacyGreen,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Text(
                          _statusText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 3D Liquid Glass Sphere + Animated PRIVACY AI Typography
                  Column(
                    children: [
                      ScaleTransition(
                        scale: Tween<double>(begin: 0.72, end: 1.0).animate(logoScale),
                        child: FadeTransition(
                          opacity: logoScale,
                          child: const LiquidGlassSphere(size: 196, showShield: true),
                        ),
                      ),
                      const SizedBox(height: 18),
                      AnimatedBuilder(
                        animation: titleFade,
                        builder: (_, __) => Opacity(
                          opacity: titleFade.value,
                          child: Transform.scale(
                            scale: 0.94 + 0.06 * titleFade.value,
                            child: Column(
                              children: [
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  children: List.generate('PRIVACY AI'.length, (i) {
                                    final ch = 'PRIVACY AI'[i];
                                    final charStart = i * 0.06;
                                    final charProgress = ((titleFade.value - charStart) / 0.45).clamp(0.0, 1.0);
                                    return Opacity(
                                      opacity: charProgress,
                                      child: Transform.translate(
                                        offset: Offset(0, (1 - charProgress) * 8),
                                        child: Text(
                                          ch,
                                          style: TextStyle(
                                            color: isDark ? Colors.white : const Color(0xFF20232A),
                                            fontSize: 32,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.8,
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'INTELLIGENT PRIVACY PROTECTION',
                                  style: TextStyle(
                                    color: isDark ? AppColors.mistGrey : AppColors.lightMutedText,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 2.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Subtle bottom progress pill
                  SizedBox(
                    width: 140,
                    child: AnimatedBuilder(
                      animation: _seq,
                      builder: (_, __) => ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: _seq.value,
                          minHeight: 3.5,
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDark ? Colors.white.withValues(alpha: 0.82) : AppColors.graphite,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 2. Onboarding Screen
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  final _slides = const [
    (
      Icons.shield_outlined,
      'Protection Motivation AI',
      'Evaluates your privacy threat and coping appraisals alongside mobile app context factors using 7 machine learning models.',
    ),
    (
      Icons.auto_graph_rounded,
      'Explainable AI (SHAP)',
      'See exactly which PMT or app-context factors pushed your prediction toward protective or non-protective behavior.',
    ),
    (
      Icons.lock_outline_rounded,
      'Explicit Consent & Control',
      'No hidden app scanning or contact scraping. Export or permanently delete your research data anytime.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Skip', style: TextStyle(color: AppColors.metallicSilver)),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemCount: _slides.length,
                  itemBuilder: (_, i) {
                    final (icon, title, desc) = _slides[i];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.elevatedCard,
                            border: Border.all(color: AppColors.electricLavender.withOpacity(0.6)),
                          ),
                          child: Icon(icon, size: 64, color: AppColors.electricLavender),
                        ),
                        const SizedBox(height: 32),
                        Text(title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                        const SizedBox(height: 14),
                        Text(desc, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _page == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _page == i ? AppColors.electricLavender : AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PgPrimaryButton(
                label: _page == _slides.length - 1 ? 'Get Started' : 'Continue',
                onPressed: () {
                  if (_page < _slides.length - 1) {
                    _controller.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
                  } else {
                    context.go('/login');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 4. User Login Screen
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            child: Column(
              children: [
                const LiquidGlassSphere(size: 132, showShield: true),
                const SizedBox(height: 10),
                Text(
                  'PRIVACY AI',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: isDark ? Colors.white : AppColors.deepCharcoal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sign in to continue to your private workspace',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.mistGrey : AppColors.lightMutedText,
                  ),
                ),
                const SizedBox(height: 24),
                LiquidGlassContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LiquidGlassTextField(
                        controller: _emailCtrl,
                        label: 'Email Address',
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),
                      LiquidGlassTextField(
                        controller: _passCtrl,
                        label: 'Password',
                        icon: Icons.lock_outline_rounded,
                        obscureText: _obscure,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            size: 19,
                            color: isDark ? Colors.white.withValues(alpha: 0.72) : AppColors.graphite,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => _showForgotPasswordDialog(context, ref),
                          child: Text(
                            'Forgot Password?',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: isDark ? AppColors.softBlue : AppColors.graphite,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      if (auth.error != null) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            auth.error!,
                            style: const TextStyle(color: AppColors.error, fontSize: 12.5, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      LiquidGlassButton(
                        label: 'Sign In',
                        loading: auth.loading,
                        onPressed: () async {
                          final ok = await ref.read(authProvider.notifier).login(_emailCtrl.text.trim(), _passCtrl.text);
                          if (ok && context.mounted) {
                            final consent = ref.read(authProvider).consent;
                            final hasConsent = consent?['assessment_collection_consented'] == true;
                            context.go(hasConsent ? '/dashboard' : '/consent');
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      LiquidGlassButton(
                        label: 'Create Account',
                        primary: false,
                        onPressed: () => context.go('/register'),
                      ),
                    ],
                  ),
                ),
                if (!AppConfig.isProduction) ...[
                  const SizedBox(height: 14),
                  TextButton.icon(
                    icon: const Icon(Icons.dns_outlined, size: 16, color: AppColors.mutedSilver),
                    label: const Text('Dev Server Settings', style: TextStyle(color: AppColors.mutedSilver)),
                    onPressed: () => _showServerDialog(context, ref),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showForgotPasswordDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController(text: _emailCtrl.text.trim());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset Password'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Account Email')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              try {
                final res = await ref.read(apiClientProvider).dio.post('/auth/forgot-password', data: {'email': ctrl.text.trim()});
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res.data['message'] ?? 'Reset instructions sent.')),
                  );
                }
              } catch (_) {}
            },
            child: const Text('Send Link'),
          ),
        ],
      ),
    );
  }

  void _showServerDialog(BuildContext context, WidgetRef ref) {
    final client = ref.read(apiClientProvider);
    final ctrl = TextEditingController(text: client.dio.options.baseUrl);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.secondaryBg,
        title: const Text('Development Server URL'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'https://api.privacyguard.example.com/api/v1'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await client.setBaseUrl(ctrl.text);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save', style: TextStyle(color: AppColors.electricLavender)),
          ),
        ],
      ),
    );
  }
}

/// 3. User Registration Screen
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    return Scaffold(
      appBar: const CustomAppBar(title: 'Create Account'),
      body: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: Column(
            children: [
              const LiquidGlassSphere(size: 112, showShield: true),
              const SizedBox(height: 18),
              LiquidGlassContainer(
                child: Column(
                  children: [
                    LiquidGlassTextField(
                      controller: _nameCtrl,
                      label: 'Display Name',
                      icon: Icons.person_outline_rounded,
                    ),
                    const SizedBox(height: 14),
                    LiquidGlassTextField(
                      controller: _emailCtrl,
                      label: 'Email Address',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),
                    LiquidGlassTextField(
                      controller: _passCtrl,
                      label: 'Password (min 8 chars)',
                      icon: Icons.lock_outline_rounded,
                      obscureText: true,
                    ),
                    if (auth.error != null) ...[
                      const SizedBox(height: 12),
                      Text(auth.error!, style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w500)),
                    ],
                    const SizedBox(height: 20),
                    LiquidGlassButton(
                      label: 'Register & Review Consent',
                      loading: auth.loading,
                      onPressed: () async {
                        final ok = await ref.read(authProvider.notifier).register(
                              email: _emailCtrl.text.trim(),
                              password: _passCtrl.text,
                              displayName: _nameCtrl.text.trim(),
                            );
                        if (ok && context.mounted) context.go('/consent');
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              LiquidGlassButton(
                label: 'Already have an account? Sign In',
                primary: false,
                icon: Icons.login_rounded,
                onPressed: () => context.go('/login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 5. Consent and Privacy Introduction Screen
class ConsentIntroScreen extends ConsumerStatefulWidget {
  const ConsentIntroScreen({super.key});

  @override
  ConsumerState<ConsentIntroScreen> createState() => _ConsentIntroScreenState();
}

class _ConsentIntroScreenState extends ConsumerState<ConsentIntroScreen> {
  bool _assessment = true;
  bool _ml = true;
  bool _research = false;
  bool _push = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Informed Consent')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('How PrivacyGuard AI Works', style: TextStyle(color: AppColors.lightLavender, fontWeight: FontWeight.w700, fontSize: 16)),
                SizedBox(height: 8),
                Text(
                  '• Collects only your self-reported PMT & app-context answers.\n'
                  '• Never secretly monitors installed apps, contacts, messages, photos, or microphone.\n'
                  '• Uses ML models and SHAP to explain model behavior (not causal proof).\n'
                  '• You can export or permanently delete your data at any time.',
                  style: TextStyle(color: AppColors.lightSilver, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Assessment Data Collection (Required)'),
            subtitle: const Text('Store your questionnaire responses securely.'),
            value: _assessment,
            activeColor: AppColors.electricLavender,
            onChanged: (v) => setState(() => _assessment = v),
          ),
          SwitchListTile(
            title: const Text('ML Prediction & SHAP Explanation (Required)'),
            subtitle: const Text('Process your responses to predict behavior and compute SHAP values.'),
            value: _ml,
            activeColor: AppColors.electricLavender,
            onChanged: (v) => setState(() => _ml = v),
          ),
          SwitchListTile(
            title: const Text('Anonymized Research Sharing (Optional)'),
            value: _research,
            activeColor: AppColors.electricLavender,
            onChanged: (v) => setState(() => _research = v),
          ),
          SwitchListTile(
            title: const Text('Weekly Privacy Reminders (Optional)'),
            value: _push,
            activeColor: AppColors.electricLavender,
            onChanged: (v) => setState(() => _push = v),
          ),
          const SizedBox(height: 24),
          PgPrimaryButton(
            label: 'Confirm Consent & Continue',
            onPressed: (_assessment && _ml)
                ? () async {
                    final ok = await ref.read(authProvider.notifier).updateConsent(
                          assessmentConsented: _assessment,
                          mlConsented: _ml,
                          researchSharing: _research,
                          pushConsented: _push,
                        );
                    if (ok && context.mounted) context.go('/dashboard');
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
