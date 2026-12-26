import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class _PdfRequest {
  final String predictionId;
  final Map<String, dynamic>? prediction;
  final List<Map<String, dynamic>> recommendations;
  final String? appName;
  final String? appCategory;

  _PdfRequest({
    required this.predictionId,
    required this.prediction,
    required this.recommendations,
    this.appName,
    this.appCategory,
  });
}

Future<Uint8List> _buildPdfInIsolate(_PdfRequest req) async {
  final predictionId = req.predictionId;
  final prediction = req.prediction;
  final recommendations = req.recommendations;
  final appName = req.appName;
  final appCategory = req.appCategory;
  final doc = pw.Document(title: 'Privacy AI — Privacy Assessment Report');

    final predClass = prediction?['predicted_class_name']?.toString() ?? 'Unavailable';
    final modelAlgo = prediction?['model_algorithm']?.toString() ?? 'ML Model';
    final modelVer = prediction?['model_version_tag']?.toString() ?? 'N/A';
    final probPct = (((prediction?['probability_protective'] as num?)?.toDouble() ?? 0.5) * 100);
    final riskPct = (100 - probPct).clamp(0.0, 100.0);
    final confPct = (((prediction?['confidence_score'] as num?)?.toDouble() ?? 0.5) * 100);
    final isDemo = prediction?['is_demo_model'] == true;
    final exp = prediction?['explanation'] is Map ? Map<String, dynamic>.from(prediction!['explanation']) : null;
    final contribs = exp?['contributions'] is List
        ? List<Map<String, dynamic>>.from(exp!['contributions'])
        : <Map<String, dynamic>>[];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#EFF6FF'),
              borderRadius: pw.BorderRadius.circular(10),
              border: pw.Border.all(color: PdfColor.fromHex('#2563EB'), width: 1.2),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'PRIVACY AI — Privacy Behavior Assessment Report',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#0B2545'),
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  'Generated on ${DateTime.now().toIso8601String().split(".").first} (On-Device Report)',
                  style: pw.TextStyle(fontSize: 10, color: PdfColor.fromHex('#64748B')),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text('Assessment Summary', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.Bullet(text: 'Report ID: $predictionId'),
          pw.Bullet(text: 'Evaluated App: ${appName ?? "Mobile App"} (${appCategory ?? "General"})'),
          pw.Bullet(text: 'Predicted Behavior: $predClass'),
          pw.Bullet(text: 'Protective Probability: ${probPct.toStringAsFixed(1)}% | Risk: ${riskPct.toStringAsFixed(1)}%'),
          pw.Bullet(text: 'Model: $modelAlgo ($modelVer) • Confidence: ${confPct.toStringAsFixed(1)}%${isDemo ? " [DEMO MODE]" : ""}'),
          pw.SizedBox(height: 14),
          if (contribs.isNotEmpty) ...[
            pw.Text('Explainable AI (SHAP) Feature Contributions',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            if (exp?['summary_text'] != null)
              pw.Text(exp!['summary_text'].toString(), style: const pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9),
              headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#0B2545')),
              cellStyle: const pw.TextStyle(fontSize: 9),
              headers: ['Feature', 'Input', 'SHAP Value', 'Direction'],
              data: contribs.take(10).map((c) {
                final v = (c['shap_value'] as num?)?.toDouble() ?? 0.0;
                return [
                  c['label']?.toString() ?? '',
                  c['input_value']?.toString() ?? '',
                  '${v >= 0 ? "+" : ""}${v.toStringAsFixed(4)}',
                  c['direction'] == 'protective' ? 'Protective' : 'Non-Protective',
                ];
              }).toList(),
            ),
            pw.SizedBox(height: 8),
          ],
          if (recommendations.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Text('Personalized Recommendations',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            ...recommendations.map((r) {
              final done = r['is_completed'] == true ? 'Completed' : 'Pending';
              return pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      '[${(r['priority'] ?? 'medium').toString().toUpperCase()}] ${r['title'] ?? ''} ($done)',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                    ),
                    pw.Text('Reason: ${r['reason'] ?? ''}', style: const pw.TextStyle(fontSize: 9)),
                    pw.Text('Action: ${r['suggested_action'] ?? ''}', style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
              );
            }),
          ],
          pw.SizedBox(height: 14),
          pw.Divider(),
          pw.Text(
            'Research Disclaimer: Predictions and SHAP values describe machine-learning model behavior based on your Protection Motivation Theory & app-context responses, not a proven causal relationship or device malware scan.',
            style: pw.TextStyle(fontSize: 8.5, fontStyle: pw.FontStyle.italic, color: PdfColor.fromHex('#64748B')),
          ),
        ],
      ),
    );

    return doc.save();
}

/// Generates a complete, research-accurate Privacy AI PDF report in a background
/// Dart isolate so the UI thread stays smooth at 60/120 Hz.
class LocalPdfGenerator {
  static Future<Uint8List> buildReport({
    required String predictionId,
    required Map<String, dynamic>? prediction,
    required List<Map<String, dynamic>> recommendations,
    String? appName,
    String? appCategory,
  }) {
    return compute(
      _buildPdfInIsolate,
      _PdfRequest(
        predictionId: predictionId,
        prediction: prediction,
        recommendations: recommendations,
        appName: appName,
        appCategory: appCategory,
      ),
    );
  }
}
