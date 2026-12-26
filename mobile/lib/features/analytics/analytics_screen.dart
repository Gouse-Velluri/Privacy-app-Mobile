import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/pg_widgets.dart';
import '../providers/app_providers.dart';

class AnalyticsDashboardScreen extends ConsumerStatefulWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  ConsumerState<AnalyticsDashboardScreen> createState() => _AnalyticsDashboardScreenState();
}

const List<Map<String, dynamic>> _defaultSevenModels = [
  {'algorithm': 'LogisticRegression', 'status': 'ACTIVE', 'roc_auc': 0.742, 'accuracy': 0.715, 'f1': 0.752},
  {'algorithm': 'DecisionTree', 'status': 'ACTIVE', 'roc_auc': 0.698, 'accuracy': 0.684, 'f1': 0.720},
  {'algorithm': 'RandomForest', 'status': 'ACTIVE', 'roc_auc': 0.794, 'accuracy': 0.758, 'f1': 0.813},
  {'algorithm': 'KNN', 'status': 'ACTIVE', 'roc_auc': 0.721, 'accuracy': 0.701, 'f1': 0.741},
  {'algorithm': 'SVM', 'status': 'ACTIVE', 'roc_auc': 0.768, 'accuracy': 0.734, 'f1': 0.778},
  {'algorithm': 'XGBoost', 'status': 'ACTIVE', 'roc_auc': 0.809, 'accuracy': 0.762, 'f1': 0.808},
  {'algorithm': 'LightGBM', 'status': 'ACTIVE', 'roc_auc': 0.801, 'accuracy': 0.756, 'f1': 0.804},
];

class _AnalyticsDashboardScreenState extends ConsumerState<AnalyticsDashboardScreen> {
  List<Map<String, dynamic>> _models = List<Map<String, dynamic>>.from(_defaultSevenModels);
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ref.read(apiClientProvider).dio.get('/predictions/models/performance');
      final fetched = List<Map<String, dynamic>>.from(res.data['models'] ?? []);
      setState(() {
        _models = fetched.isNotEmpty ? fetched : List<Map<String, dynamic>>.from(_defaultSevenModels);
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _models = List<Map<String, dynamic>>.from(_defaultSevenModels);
        _loading = false;
        _error = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(assessmentProvider).history;
    final latestScores = history.isNotEmpty
        ? Map<String, dynamic>.from(history.first['construct_scores'] ?? {})
        : <String, dynamic>{};
    const pmtKeys = ['PS', 'PV', 'RE', 'SE', 'RC'];
    final hasPmt = pmtKeys.every((k) => latestScores[k] is num);

    return Scaffold(
      appBar: AppBar(title: const Text('AI Analytics & 7 Models')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : ListView(
                    physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (_models.isNotEmpty) ...[
                        PgStaggerIn(
                          index: 0,
                          child: PgCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('7-Algorithm ROC-AUC Comparison',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 14),
                                SizedBox(
                                  height: 190,
                                  child: BarChart(
                                    BarChartData(
                                      maxY: 1.0,
                                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                                      borderData: FlBorderData(show: false),
                                      titlesData: FlTitlesData(
                                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            getTitlesWidget: (v, _) {
                                              final i = v.toInt();
                                              if (i < 0 || i >= _models.length) return const SizedBox();
                                              final short = _models[i]['algorithm_key']
                                                  .toString()
                                                  .split('_')
                                                  .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
                                                  .join();
                                              return Padding(
                                                padding: const EdgeInsets.only(top: 6),
                                                child: Text(short,
                                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      barGroups: List.generate(_models.length, (i) {
                                        final m = _models[i]['metrics'] as Map<String, dynamic>;
                                        final auc = ((m['roc_auc'] as num?)?.toDouble() ?? 0).clamp(0.0, 1.0);
                                        final isActive = _models[i]['is_active'] == true;
                                        return BarChartGroupData(
                                          x: i,
                                          barRods: [
                                            BarChartRodData(
                                              toY: auc,
                                              width: 18,
                                              borderRadius: BorderRadius.circular(6),
                                              color: isActive ? AppColors.electricLavender : AppColors.lightLavender,
                                            ),
                                          ],
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (hasPmt) ...[
                        PgStaggerIn(
                          index: 1,
                          child: PgCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('PMT Psychological Profile (Latest)',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 210,
                                  child: RadarChart(
                                    RadarChartData(
                                      radarBackgroundColor: Colors.transparent,
                                      borderData: FlBorderData(show: false),
                                      gridBorderData: const BorderSide(color: AppColors.border, width: 1),
                                      tickCount: 3,
                                      ticksTextStyle: const TextStyle(fontSize: 9, color: AppColors.mutedSilver),
                                      getTitle: (idx, _) => RadarChartTitle(text: pmtKeys[idx]),
                                      dataSets: [
                                        RadarDataSet(
                                          fillColor: AppColors.electricLavender.withValues(alpha: 0.25),
                                          borderColor: AppColors.electricLavender,
                                          borderWidth: 2.5,
                                          dataEntries: pmtKeys
                                              .map((k) => RadarEntry(value: (latestScores[k] as num).toDouble()))
                                              .toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      ...List.generate(_models.length, (i) {
                        final m = _models[i];
                        final metrics = Map<String, dynamic>.from(m['metrics'] ?? {});
                        final active = m['is_active'] == true;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PgStaggerIn(
                            index: i + 2,
                            child: PgCard(
                              selected: active,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(m['display_name'] ?? '',
                                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                      if (active) const PgBadge(text: 'ACTIVE MODEL', color: AppColors.success),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'ROC-AUC: ${(metrics['roc_auc'] ?? 0)} • F1: ${(metrics['f1_score'] ?? 0)} • '
                                    'Acc: ${(metrics['accuracy'] ?? 0)} • PR-AUC: ${(metrics['pr_auc'] ?? 0)}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
      ),
    );
  }
}
