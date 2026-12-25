import 'package:supabase_flutter/supabase_flutter.dart';

/// Lightweight Supabase client wrapper for PrivacyGuard AI.
/// Used for cloud persistence & optional consented synchronization alongside
/// the Flask ML/SHAP API.
class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> syncAssessmentSummary({
    required String userEmail,
    required String appName,
    required String predictedClass,
    required double probabilityProtective,
  }) async {
    try {
      await client.from('assessment_summaries').insert({
        'user_email': userEmail,
        'app_name': appName,
        'predicted_class': predictedClass,
        'probability_protective': probabilityProtective,
      });
    } catch (_) {
      // Non-blocking cloud sync; primary record lives in Flask PostgreSQL
    }
  }
}
