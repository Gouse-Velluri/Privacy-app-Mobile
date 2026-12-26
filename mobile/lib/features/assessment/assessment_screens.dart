import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/motion/motion_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/animated_shield.dart';
import '../../core/widgets/cyber_3d_visuals.dart';
import '../../core/widgets/pg_widgets.dart';
import '../providers/app_providers.dart';

/// 7. Privacy Assessment Introduction Screen
class AssessmentIntroScreen extends ConsumerWidget {
  const AssessmentIntroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Assessment')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PgBadge(text: '2-PART RESEARCH INSTRUMENT'),
            const SizedBox(height: 14),
            Text('Protection Motivation & App Context', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            const Text(
              'Part 1 measures PMT constructs (PS, PV, RE, SE, RC). Part 2 captures manual app-context '
              'characteristics (eWOM, Permission Depth, Policy Readability, App Sensitivity, Other Characteristics).',
            ),
            const SizedBox(height: 20),
            PgCard(
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Encrypted Save & Resume', style: TextStyle(color: AppColors.lightLavender, fontWeight: FontWeight.w600)),
                  SizedBox(height: 6),
                  Text('Your in-progress answers are encrypted locally and restored automatically if you pause.'),
                ],
              ),
            ),
            const Spacer(),
            PgPrimaryButton(
              label: 'Load Questionnaire & Start',
              onPressed: () async {
                await ref.read(assessmentProvider.notifier).loadQuestionnaire();
                if (context.mounted) context.push('/assessment/pmt');
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: const PgBottomNav(currentIndex: 1),
    );
  }
}

/// 8. PMT Questionnaire Screen
class PmtQuestionnaireScreen extends ConsumerStatefulWidget {
  const PmtQuestionnaireScreen({super.key});

  @override
  ConsumerState<PmtQuestionnaireScreen> createState() => _PmtQuestionnaireScreenState();
}

class _PmtQuestionnaireScreenState extends ConsumerState<PmtQuestionnaireScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(assessmentProvider);
    final pmtQuestions = flow.questions.where((q) => q['section'] == 'pmt').toList();

    if (flow.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.electricLavender)));
    }
    if (pmtQuestions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('PMT Questionnaire')),
        body: const Center(child: Text('No PMT questions loaded.')),
      );
    }

    final q = pmtQuestions[_index];
    final code = q['question_code'] as String;
    final currentVal = (flow.answers[code] as num?)?.toDouble() ?? 4.0;
    final progress = (_index + 1) / pmtQuestions.length;

    return Scaffold(
      appBar: AppBar(title: Text('PMT (${_index + 1}/${pmtQuestions.length})')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.cardBg,
              valueColor: const AlwaysStoppedAnimation(AppColors.electricLavender),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: AnimatedSwitcher(
                duration: effectiveMotionConfig(context, ref).transitionDuration,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: Column(
                  key: ValueKey(code),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PgBadge(text: 'Construct: ${q['construct']}'),
                        const SizedBox(width: 8),
                        if (q['is_supplementary'] == true)
                          const PgBadge(text: 'Supplementary', color: AppColors.metallicSilver),
                      ],
                    ),
                    const SizedBox(height: 16),
                    PgCard(
                      child: Text(
                        q['prompt_text'] ?? '',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.primaryText),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Your Rating: ${currentVal.round()} / 7',
                        style: const TextStyle(color: AppColors.lightLavender, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(7, (i) {
                        final n = i + 1;
                        final selected = currentVal.round() == n;
                        return GestureDetector(
                          onTap: () => ref.read(assessmentProvider.notifier).setAnswer(code, n),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? AppColors.electricLavender : AppColors.cardBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected ? AppColors.lightLavender : AppColors.border,
                              ),
                            ),
                            child: Text(
                              '$n',
                              style: TextStyle(
                                color: selected ? Colors.white : AppColors.metallicSilver,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    Slider(
                      value: currentVal,
                      min: 1,
                      max: 7,
                      divisions: 6,
                      activeColor: AppColors.electricLavender,
                      label: currentVal.round().toString(),
                      onChanged: (v) => ref.read(assessmentProvider.notifier).setAnswer(code, v.round()),
                    ),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [Text('1 Strongly Disagree'), Text('4 Neutral'), Text('7 Strongly Agree')],
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                if (_index > 0)
                  Expanded(
                    child: PgSecondaryButton(
                      label: 'Back',
                      onPressed: () => setState(() => _index--),
                    ),
                  ),
                if (_index > 0) const SizedBox(width: 12),
                Expanded(
                  child: PgPrimaryButton(
                    label: _index == pmtQuestions.length - 1 ? 'Next: App Context' : 'Next',
                    onPressed: () {
                      // Ensure default value is saved if untouched
                      if (!flow.answers.containsKey(code)) {
                        ref.read(assessmentProvider.notifier).setAnswer(code, currentVal.round());
                      }
                      if (_index < pmtQuestions.length - 1) {
                        setState(() => _index++);
                      } else {
                        context.push('/assessment/context');
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 9. Application Context Questionnaire Screen
class AppContextQuestionnaireScreen extends ConsumerStatefulWidget {
  const AppContextQuestionnaireScreen({super.key});

  @override
  ConsumerState<AppContextQuestionnaireScreen> createState() => _AppContextQuestionnaireScreenState();
}

class _AppContextQuestionnaireScreenState extends ConsumerState<AppContextQuestionnaireScreen> {
  final _appNameCtrl = TextEditingController();
  String _category = 'Social';

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(assessmentProvider);
    final ctxQuestions = flow.questions.where((q) => q['section'] == 'app_context').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Application Context')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _appNameCtrl,
            decoration: const InputDecoration(
              labelText: 'Target App Name (e.g., Banking App, Social App)',
              hintText: 'Entered manually — we never scan installed apps',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(labelText: 'App Category'),
            items: ['Social', 'Finance', 'Health', 'Shopping', 'Utility']
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _category = v ?? 'Social'),
          ),
          const SizedBox(height: 20),
          ...ctxQuestions.map((q) {
            final code = q['question_code'] as String;
            final type = q['response_type'] as String;
            final val = flow.answers[code];

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: PgCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PgBadge(text: 'Construct: ${q['construct']}'),
                    const SizedBox(height: 8),
                    Text(q['prompt_text'] ?? '', style: const TextStyle(color: AppColors.primaryText)),
                    const SizedBox(height: 10),
                    if (type == 'categorical')
                      DropdownButtonFormField<String>(
                        value: (val as String?) ?? 'medium',
                        items: const [
                          DropdownMenuItem(value: 'low', child: Text('Low (Utility / Offline)')),
                          DropdownMenuItem(value: 'medium', child: Text('Medium (Social / Media)')),
                          DropdownMenuItem(value: 'high', child: Text('High (Location / Identity)')),
                          DropdownMenuItem(value: 'critical', child: Text('Critical (Banking / Health)')),
                        ],
                        onChanged: (v) => ref.read(assessmentProvider.notifier).setAnswer(code, v ?? 'medium'),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Value: ${(val as num?)?.round() ?? (type == 'integer' ? 4 : 4)}',
                            style: const TextStyle(color: AppColors.lightLavender, fontWeight: FontWeight.w600),
                          ),
                          Slider(
                            value: ((val as num?)?.toDouble() ?? 4.0),
                            min: (q['scale_min'] as num?)?.toDouble() ?? 1.0,
                            max: (q['scale_max'] as num?)?.toDouble() ?? 7.0,
                            divisions: ((q['scale_max'] as int? ?? 7) - (q['scale_min'] as int? ?? 1)),
                            activeColor: AppColors.electricLavender,
                            onChanged: (v) => ref.read(assessmentProvider.notifier).setAnswer(code, v.round()),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          PgPrimaryButton(
            label: 'Review Assessment',
            onPressed: () {
              // Fill defaults for any untouched context items
              for (final q in ctxQuestions) {
                final code = q['question_code'] as String;
                if (!flow.answers.containsKey(code)) {
                  ref.read(assessmentProvider.notifier).setAnswer(
                        code,
                        q['response_type'] == 'categorical' ? 'medium' : 4,
                      );
                }
              }
              ref.read(assessmentProvider.notifier).setAppContext(_appNameCtrl.text.trim(), _category);
              context.push('/assessment/review');
            },
          ),
        ],
      ),
    );
  }
}

/// 10. Assessment Review Screen
class AssessmentReviewScreen extends ConsumerWidget {
  const AssessmentReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(assessmentProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Review Assessment')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Target App: ${flow.appNameLabel.isEmpty ? 'Evaluated App' : flow.appNameLabel}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryText)),
                Text('Category: ${flow.appCategory}'),
                Text('Total Responses: ${flow.answers.length}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select ML Model for Prediction',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 4),
                const Text(
                  'All 7 research models are active. Choose which algorithm computes your prediction.',
                  style: TextStyle(color: AppColors.mistGrey, fontSize: 12),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    'XGBoost',
                    'LightGBM',
                    'RandomForest',
                    'LogisticRegression',
                    'DecisionTree',
                    'KNN',
                    'SVM',
                  ].map((algo) {
                    final selected = flow.selectedModelAlgorithm == algo;
                    return ChoiceChip(
                      label: Text(
                        algo,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                          color: selected ? Colors.white : AppColors.mistGrey,
                        ),
                      ),
                      selected: selected,
                      selectedColor: AppColors.privacyGreen.withValues(alpha: 0.72),
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      side: BorderSide(
                        color: selected ? AppColors.privacyGreen : AppColors.border,
                      ),
                      onSelected: (_) => ref.read(assessmentProvider.notifier).setModelAlgorithm(algo),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...flow.answers.entries.map((e) => ListTile(
                dense: true,
                title: Text(e.key, style: const TextStyle(color: AppColors.lightLavender)),
                trailing: Text('${e.value}', style: const TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.w600)),
              )),
          const SizedBox(height: 20),
          PgPrimaryButton(
            label: 'Run ${flow.selectedModelAlgorithm} & SHAP',
            icon: Icons.auto_awesome,
            onPressed: () => context.go('/assessment/loading'),
          ),
        ],
      ),
    );
  }
}

/// 11. Prediction Loading State Screen
class PredictionLoadingScreen extends ConsumerStatefulWidget {
  const PredictionLoadingScreen({super.key});

  @override
  ConsumerState<PredictionLoadingScreen> createState() => _PredictionLoadingScreenState();
}

class _PredictionLoadingScreenState extends ConsumerState<PredictionLoadingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _execute());
  }

  Future<void> _execute() async {
    final pred = await ref.read(assessmentProvider.notifier).submitAndPredict();
    if (!mounted) return;
    if (pred != null) {
      context.go('/prediction/result');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ref.read(assessmentProvider).error ?? 'Prediction failed.')),
      );
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final motion = effectiveMotionConfig(context, ref);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 190,
                height: 190,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const HolographicCore3D(size: 184),
                    LoadingShield(size: 108, reducedMotion: motion.isReduced),
                    const ScanningLineOverlay(),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const LinearProgressIndicator(
                backgroundColor: AppColors.cardBg,
                valueColor: AlwaysStoppedAnimation(AppColors.electricLavender),
              ),
              const SizedBox(height: 20),
              const Text(
                'Running ML Model & Computing Exact SHAP Contributions...',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.lightSilver, fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
