import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/animated_shield.dart';
import '../../core/widgets/pg_widgets.dart';
import '../providers/app_providers.dart';

/// 12. Prediction Results Screen
class PredictionResultScreen extends ConsumerWidget {
  const PredictionResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pred = ref.watch(assessmentProvider).latestPrediction;
    if (pred == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('No prediction available.')));
    }

    final isProtective = pred['predicted_label'] == 1;
    final probVal = ((pred['probability_protective'] as num?) ?? 0.5).toDouble();
    final prob = probVal * 100;
    final conf = ((pred['confidence_score'] as num?) ?? 0.5) * 100;
    final isDemo = pred['is_demo_model'] == true;

    return Scaffold(
      appBar: AppBar(title: const Text('Prediction Result')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          PgCard(
            selected: true,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    PgBadge(
                      text: isProtective ? 'PROTECTIVE' : 'NON-PROTECTIVE',
                      color: isProtective ? AppColors.success : AppColors.error,
                    ),
                    if (isDemo) const PgBadge(text: 'DEMO MODEL', color: AppColors.warning),
                  ],
                ),
                const SizedBox(height: 16),
                AnimatedProgressRing(
                  progress: probVal,
                  size: 110,
                  color: isProtective ? AppColors.success : AppColors.error,
                  centerLabel: '${prob.toStringAsFixed(1)}%',
                ),
                const SizedBox(height: 16),
                Text(
                  pred['predicted_class_name'] ?? '',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryText),
                ),
                const SizedBox(height: 6),
                Text('Model: ${pred['model_algorithm']} (${pred['model_version_tag']}) • Confidence: ${conf.toStringAsFixed(1)}%'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PgPrimaryButton(
            label: 'Explore Explainable AI (SHAP)',
            icon: Icons.bar_chart_rounded,
            onPressed: () => context.push('/prediction/shap'),
          ),
          const SizedBox(height: 12),
          PgSecondaryButton(
            label: 'View Personalized Recommendations',
            icon: Icons.lightbulb_outline,
            onPressed: () => context.push('/recommendations'),
          ),
          const SizedBox(height: 12),
          PgSecondaryButton(
            label: 'Export PDF Report',
            icon: Icons.picture_as_pdf_outlined,
            onPressed: () => context.push('/report/${pred['id']}'),
          ),
        ],
      ),
    );
  }
}

/// 13. Explainable AI (SHAP) Dashboard Screen
class ExplainableAiDashboardScreen extends ConsumerWidget {
  const ExplainableAiDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pred = ref.watch(assessmentProvider).latestPrediction;
    final exp = pred?['explanation'] as Map<String, dynamic>?;
    final contributions = List<Map<String, dynamic>>.from(exp?['contributions'] ?? []);
    final maxAbs = contributions.fold<double>(
      0.01,
      (m, c) => ((c['abs_shap'] as num?)?.toDouble() ?? 0.0) > m ? (c['abs_shap'] as num).toDouble() : m,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Explainable AI (SHAP)')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          PgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PgBadge(text: 'LOCAL PREDICTION ATTRIBUTION'),
                const SizedBox(height: 10),
                Text(exp?['summary_text'] ?? '', style: const TextStyle(color: AppColors.lightSilver)),
                const SizedBox(height: 8),
                Text('Model Base Value: ${exp?['base_value'] ?? 0}', style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (contributions.isNotEmpty) ...[
            PgCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('SHAP Impact Chart', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 190,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (val, _) {
                                final idx = val.toInt();
                                if (idx < 0 || idx >= contributions.length || idx >= 6) return const SizedBox();
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    '${contributions[idx]['feature']}',
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.primaryText),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: List.generate(
                          contributions.length > 6 ? 6 : contributions.length,
                          (i) {
                            final v = (contributions[i]['shap_value'] as num).toDouble();
                            return BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: v,
                                  width: 18,
                                  borderRadius: BorderRadius.circular(6),
                                  color: v >= 0 ? AppColors.electricLavender : AppColors.error,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          PgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Feature Contributions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                ...List.generate(contributions.length, (i) {
                  final c = contributions[i];
                  return ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: PgShapBar(
                      index: i,
                      label: c['label'] ?? c['feature'],
                      shapValue: (c['shap_value'] as num).toDouble(),
                      maxAbs: maxAbs,
                      inputValue: '${c['input_value']}',
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Direction: ${c['direction'] == 'protective' ? 'Pushes toward Protective Behavior' : 'Pulls toward Non-Protective Behavior'} • |SHAP| = ${c['abs_shap']}',
                          style: const TextStyle(fontSize: 12, color: AppColors.mutedSilver),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PgCard(
            child: Text(
              exp?['disclaimer'] ??
                  'SHAP values describe model behavior, not a proven causal relationship.',
              style: const TextStyle(fontSize: 12, color: AppColors.mutedSilver, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }
}

/// 14. Personalized Recommendations Screen
class PersonalizedRecommendationsScreen extends ConsumerWidget {
  const PersonalizedRecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recs = ref.watch(assessmentProvider).recommendations;

    return Scaffold(
      appBar: AppBar(title: const Text('Personalized Recommendations')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Swipe right or tap checkbox to mark completed. Guidance is educational and not guaranteed to alter model outputs.',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 14),
          if (recs.isEmpty)
            const PgCard(child: Text('Complete an assessment to generate personalized recommendations.')),
          ...recs.map((r) {
            final done = r['is_completed'] == true;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Dismissible(
                key: ValueKey(r['id']),
                direction: DismissDirection.startToEnd,
                confirmDismiss: (_) async {
                  await ref.read(assessmentProvider.notifier).toggleRecommendation(r['id'], !done);
                  return false;
                },
                background: Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 20),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.check_circle, color: AppColors.success),
                ),
                child: PgCard(
                  selected: done,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          PgBadge(text: '${(r['priority'] ?? 'medium').toString().toUpperCase()} • ${r['category']}'),
                          Checkbox(
                            value: done,
                            activeColor: AppColors.electricLavender,
                            onChanged: (v) {
                              ref.read(assessmentProvider.notifier).toggleRecommendation(r['id'], v ?? true);
                            },
                          ),
                        ],
                      ),
                      Text(r['title'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primaryText)),
                      const SizedBox(height: 6),
                      Text('Why: ${r['reason']}', style: const TextStyle(color: AppColors.lightSilver, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text('Action: ${r['suggested_action']}', style: const TextStyle(color: AppColors.lightLavender, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
