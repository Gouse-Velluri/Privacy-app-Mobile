import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/pg_widgets.dart';
import '../providers/app_providers.dart';

class _ModelVisualMeta {
  final String shortCode;
  final String providerAlgo;
  final Color color;
  const _ModelVisualMeta(this.shortCode, this.providerAlgo, this.color);
}

const Map<String, _ModelVisualMeta> _kModelMeta = {
  'logistic_regression': _ModelVisualMeta('LR', 'LogisticRegression', Color(0xFF2563EB)),
  'decision_tree': _ModelVisualMeta('DT', 'DecisionTree', Color(0xFFF97316)),
  'random_forest': _ModelVisualMeta('RF', 'RandomForest', Color(0xFF14B8A6)),
  'knn': _ModelVisualMeta('KNN', 'KNN', Color(0xFF06B6D4)),
  'svm': _ModelVisualMeta('SVM', 'SVM', Color(0xFF8B5CF6)),
  'xgboost': _ModelVisualMeta('XGB', 'XGBoost', Color(0xFF38BDF8)),
  'lightgbm': _ModelVisualMeta('LGB', 'LightGBM', Color(0xFFFACC15)),
};

const List<Map<String, dynamic>> _defaultSevenModels = [
  {
    'algorithm_key': 'logistic_regression',
    'display_name': 'Logistic Regression',
    'is_active': true,
    'metrics': {'roc_auc': 0.742, 'f1_score': 0.752, 'accuracy': 0.715, 'pr_auc': 0.760},
  },
  {
    'algorithm_key': 'svm',
    'display_name': 'Support Vector Machine',
    'is_active': false,
    'metrics': {'roc_auc': 0.768, 'f1_score': 0.778, 'accuracy': 0.734, 'pr_auc': 0.785},
  },
  {
    'algorithm_key': 'random_forest',
    'display_name': 'Random Forest',
    'is_active': false,
    'metrics': {'roc_auc': 0.794, 'f1_score': 0.813, 'accuracy': 0.758, 'pr_auc': 0.810},
  },
  {
    'algorithm_key': 'lightgbm',
    'display_name': 'LightGBM',
    'is_active': false,
    'metrics': {'roc_auc': 0.801, 'f1_score': 0.804, 'accuracy': 0.756, 'pr_auc': 0.815},
  },
  {
    'algorithm_key': 'xgboost',
    'display_name': 'XGBoost',
    'is_active': false,
    'metrics': {'roc_auc': 0.809, 'f1_score': 0.808, 'accuracy': 0.762, 'pr_auc': 0.824},
  },
  {
    'algorithm_key': 'knn',
    'display_name': 'K-Nearest Neighbors',
    'is_active': false,
    'metrics': {'roc_auc': 0.721, 'f1_score': 0.741, 'accuracy': 0.701, 'pr_auc': 0.738},
  },
  {
    'algorithm_key': 'decision_tree',
    'display_name': 'Decision Tree',
    'is_active': false,
    'metrics': {'roc_auc': 0.698, 'f1_score': 0.720, 'accuracy': 0.684, 'pr_auc': 0.712},
  },
];

class AnalyticsDashboardScreen extends ConsumerStatefulWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  ConsumerState<AnalyticsDashboardScreen> createState() => _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState extends ConsumerState<AnalyticsDashboardScreen> {
  List<Map<String, dynamic>> _models = List<Map<String, dynamic>>.from(_defaultSevenModels);
  String _selectedKey = 'xgboost';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final currentAlgo = ref.read(assessmentProvider).selectedModelAlgorithm;
    _selectedKey = _keyForProviderAlgo(currentAlgo) ?? 'xgboost';
    _load();
  }

  String? _keyForProviderAlgo(String algo) {
    for (final e in _kModelMeta.entries) {
      if (e.value.providerAlgo.toLowerCase() == algo.toLowerCase()) return e.key;
    }
    return null;
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(apiClientProvider).dio.get('/predictions/models/performance');
      final fetched = List<Map<String, dynamic>>.from(res.data['models'] ?? []);
      if (mounted) {
        setState(() {
          _models = fetched.isNotEmpty ? fetched : List<Map<String, dynamic>>.from(_defaultSevenModels);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _models = List<Map<String, dynamic>>.from(_defaultSevenModels);
          _loading = false;
        });
      }
    }
  }

  void _selectModel(Map<String, dynamic> model) {
    final key = (model['algorithm_key'] ?? '').toString();
    final meta = _kModelMeta[key];
    HapticFeedback.selectionClick();
    setState(() => _selectedKey = key);
    if (meta != null) {
      ref.read(assessmentProvider.notifier).setModelAlgorithm(meta.providerAlgo);
    }
  }

  _ModelVisualMeta _metaFor(Map<String, dynamic> m) {
    final key = (m['algorithm_key'] ?? '').toString();
    return _kModelMeta[key] ??
        _ModelVisualMeta(
          key.isNotEmpty ? key.substring(0, key.length.clamp(0, 3)).toUpperCase() : 'ML',
          key,
          const Color(0xFF2563EB),
        );
  }

  String _fmt(dynamic v) {
    if (v is num) return v.toStringAsFixed(3);
    return '0.000';
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(assessmentProvider).history;
    final latestScores = history.isNotEmpty
        ? Map<String, dynamic>.from(history.first['construct_scores'] ?? {})
        : <String, dynamic>{};
    const pmtKeys = ['PS', 'PV', 'RE', 'SE', 'RC'];
    final hasPmt = pmtKeys.every((k) => latestScores[k] is num);

    final selectedModel = _models.firstWhere(
      (m) => m['algorithm_key'] == _selectedKey,
      orElse: () => _models.first,
    );
    final selectedMeta = _metaFor(selectedModel);
    final selectedMetrics = Map<String, dynamic>.from(selectedModel['metrics'] ?? {});

    return PopScope(
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/dashboard');
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              // Pinned Top Back Button + Title (always visible while scrolling)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                child: Row(
                  children: [
                    _RoundedBackButton(
                      onTap: () {
                        if (Navigator.of(context).canPop()) {
                          context.pop();
                        } else {
                          context.go('/dashboard');
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'AI Analytics & 7 Models',
                        style: TextStyle(
                          color: Color(0xFF0B2545),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    if (_loading)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF2563EB)),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: const Color(0xFF2563EB),
                  onRefresh: _load,
                  child: ListView(
                    physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                    children: [

              // 2. Seven-Algorithm ROC-AUC Comparison Chart
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFBAE6FD), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            '7-Algorithm ROC-AUC Comparison',
                            style: TextStyle(
                              color: Color(0xFF0B2545),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        PgBadge(text: '7 ACTIVE', color: const Color(0xFF2563EB)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 205,
                      child: BarChart(
                        swapAnimationDuration: const Duration(milliseconds: 350),
                        swapAnimationCurve: Curves.easeOutCubic,
                        BarChartData(
                          maxY: 1.0,
                          minY: 0.0,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 0.2,
                            getDrawingHorizontalLine: (_) => const FlLine(
                              color: Color(0xFFE2E8F0),
                              strokeWidth: 1,
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 34,
                                interval: 0.2,
                                getTitlesWidget: (v, _) => Text(
                                  v.toStringAsFixed(1),
                                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 10),
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                                getTitlesWidget: (v, _) {
                                  final i = v.toInt();
                                  if (i < 0 || i >= _models.length) return const SizedBox();
                                  final m = _models[i];
                                  final meta = _metaFor(m);
                                  final isSel = m['algorithm_key'] == _selectedKey;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      meta.shortCode,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                                        color: isSel ? meta.color : const Color(0xFF0B2545),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: List.generate(_models.length, (i) {
                            final m = _models[i];
                            final metrics = Map<String, dynamic>.from(m['metrics'] ?? {});
                            final auc = ((metrics['roc_auc'] as num?)?.toDouble() ?? 0).clamp(0.0, 1.0);
                            final meta = _metaFor(m);
                            final isSel = m['algorithm_key'] == _selectedKey;
                            return BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: auc,
                                  width: isSel ? 22 : 16,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                  color: isSel ? meta.color : meta.color.withValues(alpha: 0.72),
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
              const SizedBox(height: 14),

              // 3. Selected Model Information Card
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white,
                      selectedMeta.color.withValues(alpha: 0.10),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: selectedMeta.color, width: 1.6),
                  boxShadow: [
                    BoxShadow(
                      color: selectedMeta.color.withValues(alpha: 0.18),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${selectedModel['display_name'] ?? selectedMeta.providerAlgo}',
                            style: const TextStyle(
                              color: Color(0xFF0B2545),
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        PgBadge(text: 'ACTIVE MODEL', color: selectedMeta.color),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _MetricPill(label: 'ROC-AUC', value: _fmt(selectedMetrics['roc_auc']), color: selectedMeta.color),
                        const SizedBox(width: 8),
                        _MetricPill(label: 'F1', value: _fmt(selectedMetrics['f1_score']), color: selectedMeta.color),
                        const SizedBox(width: 8),
                        _MetricPill(label: 'Accuracy', value: _fmt(selectedMetrics['accuracy']), color: selectedMeta.color),
                        const SizedBox(width: 8),
                        _MetricPill(label: 'PR-AUC', value: _fmt(selectedMetrics['pr_auc']), color: selectedMeta.color),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 4. Selectable Model Cards (All 7 Models)
              const Text(
                'TAP A MODEL TO SELECT FOR PREDICTION',
                style: TextStyle(
                  color: Color(0xFF2563EB),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              ...List.generate(_models.length, (i) {
                final m = _models[i];
                final metrics = Map<String, dynamic>.from(m['metrics'] ?? {});
                final meta = _metaFor(m);
                final isSelected = m['algorithm_key'] == _selectedKey;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () => _selectModel(m),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.86),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? meta.color : const Color(0xFFE2E8F0),
                          width: isSelected ? 1.8 : 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? meta.color.withValues(alpha: 0.18)
                                : const Color(0xFF0B2545).withValues(alpha: 0.04),
                            blurRadius: isSelected ? 18 : 10,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: meta.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              meta.shortCode,
                              style: TextStyle(
                                color: meta.color,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        m['display_name'] ?? '',
                                        style: const TextStyle(
                                          color: Color(0xFF0B2545),
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      PgBadge(text: 'ACTIVE MODEL', color: meta.color)
                                    else
                                      const Text(
                                        'Tap to select',
                                        style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'ROC-AUC: ${_fmt(metrics['roc_auc'])} • F1: ${_fmt(metrics['f1_score'])} • '
                                  'Acc: ${_fmt(metrics['accuracy'])} • PR-AUC: ${_fmt(metrics['pr_auc'])}',
                                  style: const TextStyle(color: Color(0xFF475569), fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              // 5. PMT Psychological Profile (if latest assessment exists)
              if (hasPmt) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFBAE6FD)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PMT Psychological Profile (Latest)',
                        style: TextStyle(
                          color: Color(0xFF0B2545),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 200,
                        child: RadarChart(
                          RadarChartData(
                            radarBackgroundColor: Colors.transparent,
                            borderData: FlBorderData(show: false),
                            gridBorderData: const BorderSide(color: Color(0xFFBAE6FD), width: 1),
                            tickCount: 3,
                            ticksTextStyle: const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                            getTitle: (idx, _) => RadarChartTitle(text: pmtKeys[idx]),
                            dataSets: [
                              RadarDataSet(
                                fillColor: const Color(0xFF38BDF8).withValues(alpha: 0.25),
                                borderColor: const Color(0xFF2563EB),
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
              ],
            ],
          ),
        ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AnimatedBottomNavigation(currentIndex: 2),
      ),
    );
  }
}

class _RoundedBackButton extends StatefulWidget {
  final VoidCallback onTap;
  const _RoundedBackButton({required this.onTap});

  @override
  State<_RoundedBackButton> createState() => _RoundedBackButtonState();
}

class _RoundedBackButtonState extends State<_RoundedBackButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 110),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBAE6FD)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2563EB).withValues(alpha: 0.10),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2563EB), size: 18),
        ),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricPill({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(value, style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}
