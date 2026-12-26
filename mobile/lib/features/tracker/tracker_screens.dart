import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/pg_widgets.dart';
import '../providers/app_providers.dart';
import 'local_pdf_generator.dart';
import 'pdf_downloader_stub.dart'
    if (dart.library.html) 'pdf_downloader_web.dart'
    if (dart.library.io) 'pdf_downloader_io.dart';

/// 15 & 17. Privacy Action Checklist & Application Privacy Checklist
class PrivacyChecklistScreen extends ConsumerWidget {
  const PrivacyChecklistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recs = ref.watch(assessmentProvider).recommendations;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Action Checklist')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PgBadge(text: 'SELF-REPORTED ACTION TRACKING'),
          const SizedBox(height: 12),
          if (recs.isEmpty)
            const PgCard(child: Text('No pending actions yet. Complete a privacy assessment first.')),
          ...recs.map((r) => CheckboxListTile(
                value: r['is_completed'] == true,
                activeColor: AppColors.electricLavender,
                title: Text(r['title'] ?? ''),
                subtitle: Text(r['suggested_action'] ?? ''),
                onChanged: (v) => ref.read(assessmentProvider.notifier).toggleRecommendation(r['id'], v ?? true),
              )),
          const SizedBox(height: 16),
          PgSecondaryButton(
            label: 'Open App Privacy Audit Checklist',
            onPressed: () => context.push('/app-checklist'),
          ),
        ],
      ),
      bottomNavigationBar: const PgBottomNav(currentIndex: 3),
    );
  }
}

/// 17. Application Privacy Checklist Screen
class AppPrivacyChecklistScreen extends StatefulWidget {
  const AppPrivacyChecklistScreen({super.key});

  @override
  State<AppPrivacyChecklistScreen> createState() => _AppPrivacyChecklistScreenState();
}

class _AppPrivacyChecklistScreenState extends State<AppPrivacyChecklistScreen> {
  final Map<String, bool> _items = {
    'Verify app only requests permissions needed for core functionality': false,
    'Review Data Safety / Privacy Nutrition Label in app store': false,
    'Disable personalized ad tracking & third-party telemetry': false,
    'Enable Two-Factor Authentication (2FA) or biometric lock': false,
    'Confirm account/data deletion option exists in app settings': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App Privacy Checklist')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: _items.keys
            .map((k) => CheckboxListTile(
                  value: _items[k],
                  activeColor: AppColors.electricLavender,
                  title: Text(k),
                  onChanged: (v) => setState(() => _items[k] = v ?? false),
                ))
            .toList(),
      ),
    );
  }
}

/// 16. Privacy Learning Centre Screen (Searchable + Bookmarkable)
class PrivacyLearningCentreScreen extends StatefulWidget {
  const PrivacyLearningCentreScreen({super.key});

  @override
  State<PrivacyLearningCentreScreen> createState() => _PrivacyLearningCentreScreenState();
}

class _PrivacyLearningCentreScreenState extends State<PrivacyLearningCentreScreen> {
  String _query = '';
  final Set<String> _bookmarks = {};

  final _modules = const [
    ('Protection Motivation Theory (PMT)', 'Theory', 'How Perceived Severity, Vulnerability, Response Efficacy, Self-Efficacy, and Response Cost shape privacy choices.'),
    ('Permission Request Depth', 'Permissions', 'Why apps requesting excessive sensitive permissions (Location, Contacts, Camera, Mic) increase privacy exposure.'),
    ('Understanding SHAP Explanations', 'Explainable AI', 'SHAP attributes each feature’s contribution to a model’s prediction relative to a baseline — not causal proof.'),
    ('Privacy Policies & Data Safety', 'Policies', 'How to read Data Safety labels, third-party sharing clauses, and retention terms before installing apps.'),
    ('Safe Authentication Practices', 'Security', 'Using strong unique passwords, passkeys, and Two-Factor Authentication (2FA) to protect sensitive accounts.'),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _modules.where((m) {
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return m.$1.toLowerCase().contains(q) || m.$2.toLowerCase().contains(q) || m.$3.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Learning Centre')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search privacy topics, permissions, SHAP...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 14),
          ...filtered.map((m) {
            final bookmarked = _bookmarks.contains(m.$1);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PgCard(
                selected: bookmarked,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        PgBadge(text: m.$2),
                        IconButton(
                          icon: Icon(
                            bookmarked ? Icons.bookmark : Icons.bookmark_border,
                            color: AppColors.electricLavender,
                          ),
                          onPressed: () => setState(() {
                            if (bookmarked) {
                              _bookmarks.remove(m.$1);
                            } else {
                              _bookmarks.add(m.$1);
                            }
                          }),
                        ),
                      ],
                    ),
                    Text(m.$1, style: const TextStyle(color: AppColors.electricLavender, fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(m.$3),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// 18. Privacy Progress Tracker Screen
class PrivacyProgressTrackerScreen extends ConsumerWidget {
  const PrivacyProgressTrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(assessmentProvider);
    final total = flow.recommendations.length;
    final done = flow.recommendations.where((r) => r['is_completed'] == true).length;
    final pct = total > 0 ? done / total : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Progress Tracker')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PgCard(
            selected: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Self-Reported Action Progress', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: pct,
                  minHeight: 10,
                  backgroundColor: AppColors.secondaryBg,
                  valueColor: const AlwaysStoppedAnimation(AppColors.success),
                ),
                const SizedBox(height: 8),
                Text('$done of $total recommended actions marked completed'),
                const SizedBox(height: 8),
                const Text(
                  'Note: Progress reflects your self-reported actions, not automated background device inspection.',
                  style: TextStyle(fontSize: 11, color: AppColors.mutedSilver),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PgSecondaryButton(
            label: 'Compare Previous vs Current Assessments',
            onPressed: () => context.push('/compare'),
          ),
        ],
      ),
    );
  }
}

/// 19. Assessment History Screen
class AssessmentHistoryScreen extends ConsumerWidget {
  const AssessmentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(assessmentProvider).history;
    final spots = <FlSpot>[];
    final ordered = history.reversed.toList();
    for (int i = 0; i < ordered.length; i++) {
      final p = ordered[i]['prediction'] as Map<String, dynamic>?;
      if (p != null) {
        spots.add(FlSpot(i.toDouble(), ((p['probability_protective'] as num) * 100).toDouble()));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Insights & History')),
      body: history.isEmpty
          ? const Center(child: Text('No assessments recorded yet.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (spots.isNotEmpty) ...[
                  PgCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Privacy Protection Trend (%)',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 170,
                          child: LineChart(
                            LineChartData(
                              minY: 0,
                              maxY: 100,
                              gridData: const FlGridData(show: true, drawVerticalLine: false),
                              borderData: FlBorderData(show: false),
                              titlesData: const FlTitlesData(
                                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              ),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: spots,
                                  isCurved: true,
                                  color: AppColors.electricLavender,
                                  barWidth: 3.5,
                                  dotData: const FlDotData(show: true),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: AppColors.lightLavender.withValues(alpha: 0.22),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                ...history.map((item) {
                  final pred = item['prediction'] as Map<String, dynamic>?;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PgCard(
                      onTap: () => context.push('/compare'),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['app_name_label'] ?? 'App',
                                  style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text('${item['app_category']} • ${item['status']}'),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (pred != null)
                                PgBadge(
                                  text: '${((pred['probability_protective'] as num) * 100).toStringAsFixed(0)}%',
                                  color: pred['predicted_class_name'].toString().contains('Non')
                                      ? AppColors.error
                                      : AppColors.success,
                                ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                onPressed: () async {
                                  await ref.read(apiClientProvider).dio.delete('/assessments/${item['id']}');
                                  await ref.read(assessmentProvider.notifier).loadHistory();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
      bottomNavigationBar: const PgBottomNav(currentIndex: 2),
    );
  }
}

/// 20. Assessment Comparison Screen
class AssessmentComparisonScreen extends ConsumerWidget {
  const AssessmentComparisonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(assessmentProvider).history;
    if (history.length < 2) {
      return Scaffold(
        appBar: AppBar(title: const Text('Assessment Comparison')),
        body: const Center(child: Text('Complete at least 2 assessments to compare previous vs current results.')),
      );
    }
    final latest = history[0];
    final prev = history[1];
    final latestScores = Map<String, dynamic>.from(latest['construct_scores'] ?? {});
    final prevScores = Map<String, dynamic>.from(prev['construct_scores'] ?? {});

    return Scaffold(
      appBar: AppBar(title: const Text('Previous vs Current')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: latestScores.keys.map((k) {
          return ListTile(
            title: Text(k, style: const TextStyle(color: AppColors.lightLavender)),
            subtitle: Text('Previous: ${prevScores[k] ?? '-'}'),
            trailing: Text('Current: ${latestScores[k]}', style: const TextStyle(fontWeight: FontWeight.bold)),
          );
        }).toList(),
      ),
    );
  }
}

/// 21. PDF Report Preview & Download Screen
class PdfReportScreen extends ConsumerStatefulWidget {
  final String predictionId;
  const PdfReportScreen({super.key, required this.predictionId});

  @override
  ConsumerState<PdfReportScreen> createState() => _PdfReportScreenState();
}

class _PdfReportScreenState extends ConsumerState<PdfReportScreen> {
  bool _downloading = false;
  double? _progress;
  String? _savedPath;
  String? _error;
  bool _usedLocalFallback = false;
  Uint8List? _pdfBytes;

  bool _isValidPdf(List<int> bytes) {
    return bytes.length > 100 &&
        bytes[0] == 0x25 && // %
        bytes[1] == 0x50 && // P
        bytes[2] == 0x44 && // D
        bytes[3] == 0x46; // F
  }

  Future<Uint8List> _fetchOrBuildPdf() async {
    final client = ref.read(apiClientProvider);
    Object? lastErr;
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final res = await client.dio.get<List<int>>(
          '/reports/${widget.predictionId}/pdf',
          options: Options(
            responseType: ResponseType.bytes,
            sendTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 60),
          ),
          onReceiveProgress: (rec, total) {
            if (mounted && total > 0) {
              setState(() => _progress = rec / total);
            }
          },
        );
        final bytes = res.data ?? [];
        if (_isValidPdf(bytes)) {
          _usedLocalFallback = false;
          return Uint8List.fromList(bytes);
        }
        throw StateError('Invalid PDF bytes received');
      } catch (e) {
        lastErr = e;
        if (attempt < 2) {
          await Future.delayed(Duration(milliseconds: 700 * (1 << attempt)));
        }
      }
    }

    // Fallback: generate complete PDF on-device when local report data exists
    final flow = ref.read(assessmentProvider);
    final pred = flow.latestPrediction;
    if (pred != null) {
      _usedLocalFallback = true;
      return LocalPdfGenerator.buildReport(
        predictionId: widget.predictionId,
        prediction: pred,
        recommendations: flow.recommendations,
        appName: flow.appNameLabel.isEmpty ? 'Mobile App' : flow.appNameLabel,
        appCategory: flow.appCategory,
      );
    }
    throw lastErr ?? StateError('Report unavailable');
  }

  Future<void> _download() async {
    setState(() {
      _downloading = true;
      _progress = null;
      _error = null;
    });
    try {
      final bytes = await _fetchOrBuildPdf();
      final shortId = widget.predictionId.length >= 8
          ? widget.predictionId.substring(0, 8)
          : widget.predictionId;
      final filename = 'privacyguard_report_$shortId.pdf';
      final result = await saveAndOpenPdf(bytes, filename);
      if (mounted) {
        setState(() {
          _pdfBytes = bytes;
          _savedPath = result;
          _downloading = false;
          _progress = 1.0;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _error = 'Unable to download or generate PDF report. Tap Retry.';
        });
      }
    }
  }

  Future<void> _previewPdf() async {
    setState(() {
      _downloading = true;
      _error = null;
    });
    try {
      final bytes = _pdfBytes ?? await _fetchOrBuildPdf();
      if (mounted) setState(() => _pdfBytes = bytes);
      await Printing.layoutPdf(onLayout: (_) async => bytes);
    } catch (_) {
      if (mounted) setState(() => _error = 'PDF preview failed. Tap Retry.');
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _sharePdf() async {
    try {
      final bytes = _pdfBytes ?? await _fetchOrBuildPdf();
      if (mounted) setState(() => _pdfBytes = bytes);
      final shortId = widget.predictionId.length >= 8
          ? widget.predictionId.substring(0, 8)
          : widget.predictionId;
      await Printing.sharePdf(bytes: bytes, filename: 'privacyguard_report_$shortId.pdf');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final pred = ref.watch(assessmentProvider).latestPrediction;
    final prob = ((pred?['probability_protective'] as num?)?.toDouble() ?? 0.5) * 100;
    final rest = (100 - prob).clamp(0.0, 100.0);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Report & Visual Summary'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Assessment Visual Report', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Includes predicted behavior, SHAP feature contributions, recommendations, and research disclaimers.'),
                const SizedBox(height: 16),
                SizedBox(
                  height: 170,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: 38,
                      sectionsSpace: 3,
                      sections: [
                        PieChartSectionData(
                          value: prob,
                          title: '${prob.toStringAsFixed(0)}%\nProtect',
                          color: AppColors.royalBlue,
                          radius: 52,
                          titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        PieChartSectionData(
                          value: rest,
                          title: '${rest.toStringAsFixed(0)}%\nRisk',
                          color: AppColors.accentYellow,
                          radius: 48,
                          titleStyle: const TextStyle(color: AppColors.navy, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_downloading) ...[
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: _progress),
                ],
                if (_savedPath != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _usedLocalFallback
                        ? 'Generated locally on device & saved: $_savedPath'
                        : 'Downloaded & saved: $_savedPath',
                    style: const TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 12.5)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          PgPrimaryButton(
            label: _error != null ? 'Retry PDF Download' : 'Download & Open PDF Report',
            icon: Icons.download_rounded,
            loading: _downloading,
            onPressed: _download,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: PgSecondaryButton(
                  label: 'Preview PDF',
                  icon: Icons.preview_rounded,
                  onPressed: _downloading ? null : _previewPdf,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PgSecondaryButton(
                  label: 'Share PDF',
                  icon: Icons.share_rounded,
                  onPressed: _downloading ? null : _sharePdf,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
