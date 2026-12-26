import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/network/api_client.dart';
import '../../core/notifications/live_notification_service.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

class AuthState {
  final bool isAuthenticated;
  final Map<String, dynamic>? user;
  final Map<String, dynamic>? consent;
  final bool loading;
  final String? error;

  const AuthState({
    this.isAuthenticated = false,
    this.user,
    this.consent,
    this.loading = false,
    this.error,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    Map<String, dynamic>? user,
    Map<String, dynamic>? consent,
    bool? loading,
    String? error,
  }) =>
      AuthState(
        isAuthenticated: isAuthenticated ?? this.isAuthenticated,
        user: user ?? this.user,
        consent: consent ?? this.consent,
        loading: loading ?? this.loading,
        error: error,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _client;
  final Ref _ref;
  AuthNotifier(this._client, this._ref) : super(const AuthState());

  Future<bool> tryRestoreSession() async {
    final token = await _client.storage.read(key: 'access_token');
    if (token == null || token.isEmpty) return false;
    try {
      final me = await _client.dio.get('/auth/me');
      final consent = await _client.dio.get('/privacy/consent');
      state = state.copyWith(
        isAuthenticated: true,
        user: Map<String, dynamic>.from(me.data),
        consent: Map<String, dynamic>.from(consent.data),
      );
      return true;
    } catch (_) {
      await _client.clearTokens();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    if (email.trim().isEmpty || !email.contains('@')) {
      state = state.copyWith(error: 'Please enter a valid email address.');
      return false;
    }
    if (password.isEmpty) {
      state = state.copyWith(error: 'Please enter your password.');
      return false;
    }
    state = state.copyWith(loading: true, error: null);
    try {
      dynamic res;
      try {
        res = await _client.dio.post('/auth/login', data: {'email': email.trim(), 'password': password});
      } catch (e) {
        final is502 = e.toString().contains('502') || e.toString().contains('503');
        if (is502) {
          try { await _client.dio.get('/health/live'); } catch (_) {}
          await Future.delayed(const Duration(seconds: 2));
          res = await _client.dio.post('/auth/login', data: {'email': email.trim(), 'password': password});
        } else {
          rethrow;
        }
      }
      await _client.saveTokens(res.data['access_token'], res.data['refresh_token']);
      final consent = await _client.dio.get('/privacy/consent');
      state = state.copyWith(
        isAuthenticated: true,
        user: Map<String, dynamic>.from(res.data['user']),
        consent: Map<String, dynamic>.from(consent.data),
        loading: false,
      );
      _ref.read(liveNotificationProvider.notifier).emit(
            title: 'Welcome back',
            detail: 'Signed in as ${res.data['user']?['display_name'] ?? email}',
            type: LiveEventType.authSuccess,
          );
      return true;
    } catch (e) {
      final msg = ApiErrorMapper.friendlyMessage(e);
      state = state.copyWith(loading: false, error: msg);
      _ref.read(liveNotificationProvider.notifier).emit(
            title: 'Authentication issue',
            detail: msg,
            type: LiveEventType.authError,
          );
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = displayName.trim();
    if (cleanName.isEmpty) {
      state = state.copyWith(error: 'Display name is required.');
      return false;
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      state = state.copyWith(error: 'Please enter a valid email address.');
      return false;
    }
    if (password.length < 8) {
      state = state.copyWith(error: 'Password must be at least 8 characters long.');
      return false;
    }
    state = state.copyWith(loading: true, error: null);
    try {
      dynamic res;
      try {
        res = await _client.dio.post('/auth/register', data: {
          'email': cleanEmail,
          'password': password,
          'display_name': cleanName,
        });
      } catch (e) {
        final is502 = e.toString().contains('502') || e.toString().contains('503');
        if (is502) {
          try { await _client.dio.get('/health/live'); } catch (_) {}
          await Future.delayed(const Duration(seconds: 2));
          res = await _client.dio.post('/auth/register', data: {
            'email': cleanEmail,
            'password': password,
            'display_name': cleanName,
          });
        } else {
          rethrow;
        }
      }
      await _client.saveTokens(res.data['access_token'], res.data['refresh_token']);
      final consent = await _client.dio.get('/privacy/consent');
      state = state.copyWith(
        isAuthenticated: true,
        user: Map<String, dynamic>.from(res.data['user']),
        consent: Map<String, dynamic>.from(consent.data),
        loading: false,
      );
      _ref.read(liveNotificationProvider.notifier).emit(
            title: 'Account created',
            detail: 'Welcome, $cleanName',
            type: LiveEventType.authSuccess,
          );
      return true;
    } catch (e) {
      final msg = ApiErrorMapper.friendlyMessage(e);
      state = state.copyWith(loading: false, error: msg);
      _ref.read(liveNotificationProvider.notifier).emit(
            title: 'Registration issue',
            detail: msg,
            type: LiveEventType.authError,
          );
      return false;
    }
  }

  Future<bool> updateConsent({
    required bool assessmentConsented,
    required bool mlConsented,
    required bool researchSharing,
    required bool pushConsented,
  }) async {
    try {
      final res = await _client.dio.patch('/privacy/consent', data: {
        'assessment_collection_consented': assessmentConsented,
        'ml_processing_consented': mlConsented,
        'research_anonymized_sharing': researchSharing,
        'push_notifications_consented': pushConsented,
      });
      state = state.copyWith(consent: Map<String, dynamic>.from(res.data));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post('/auth/logout');
    } catch (_) {}
    await _client.clearTokens();
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(apiClientProvider), ref);
});

class AssessmentFlowState {
  final List<Map<String, dynamic>> questions;
  final Map<String, dynamic> answers;
  final String appNameLabel;
  final String appCategory;
  final String selectedModelAlgorithm;
  final Map<String, dynamic>? latestPrediction;
  final List<Map<String, dynamic>> history;
  final List<Map<String, dynamic>> recommendations;
  final bool loading;
  final String? error;

  const AssessmentFlowState({
    this.questions = const [],
    this.answers = const {},
    this.appNameLabel = '',
    this.appCategory = 'Social',
    this.selectedModelAlgorithm = 'XGBoost',
    this.latestPrediction,
    this.history = const [],
    this.recommendations = const [],
    this.loading = false,
    this.error,
  });

  AssessmentFlowState copyWith({
    List<Map<String, dynamic>>? questions,
    Map<String, dynamic>? answers,
    String? appNameLabel,
    String? appCategory,
    String? selectedModelAlgorithm,
    Map<String, dynamic>? latestPrediction,
    List<Map<String, dynamic>>? history,
    List<Map<String, dynamic>>? recommendations,
    bool? loading,
    String? error,
  }) =>
      AssessmentFlowState(
        questions: questions ?? this.questions,
        answers: answers ?? this.answers,
        appNameLabel: appNameLabel ?? this.appNameLabel,
        appCategory: appCategory ?? this.appCategory,
        selectedModelAlgorithm: selectedModelAlgorithm ?? this.selectedModelAlgorithm,
        latestPrediction: latestPrediction ?? this.latestPrediction,
        history: history ?? this.history,
        recommendations: recommendations ?? this.recommendations,
        loading: loading ?? this.loading,
        error: error,
      );
}

class AssessmentFlowNotifier extends StateNotifier<AssessmentFlowState> {
  final ApiClient _client;
  final Ref _ref;
  static const _draftKey = 'encrypted_assessment_draft';

  AssessmentFlowNotifier(this._client, this._ref) : super(const AssessmentFlowState());

  Future<void> loadQuestionnaire() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final res = await _client.dio.get('/questionnaire');
      final list = List<Map<String, dynamic>>.from(res.data['questions']);
      // Restore encrypted draft if present
      final draftJson = await _client.storage.read(key: _draftKey);
      Map<String, dynamic> restored = {};
      if (draftJson != null) {
        restored = Map<String, dynamic>.from(jsonDecode(draftJson));
      }
      state = state.copyWith(questions: list, answers: restored, loading: false);
    } catch (e) {
      state = state.copyWith(loading: false, error: 'Unable to load questionnaire.');
    }
  }

  Future<void> setAnswer(String code, dynamic value) async {
    final next = Map<String, dynamic>.from(state.answers)..[code] = value;
    state = state.copyWith(answers: next);
    await _client.storage.write(key: _draftKey, value: jsonEncode(next));
  }

  void setAppContext(String name, String category) {
    state = state.copyWith(appNameLabel: name, appCategory: category);
  }

  void setModelAlgorithm(String algorithm) {
    state = state.copyWith(selectedModelAlgorithm: algorithm);
  }

  Future<Map<String, dynamic>?> submitAndPredict() async {
    state = state.copyWith(loading: true, error: null);
    _ref.read(liveNotificationProvider.notifier).emit(
          title: 'AI analysis in progress',
          detail: 'Running ${state.selectedModelAlgorithm} & SHAP explanations',
          type: LiveEventType.aiScanning,
        );
    try {
      final token = const Uuid().v4();
      final assessRes = await _client.dio.post('/assessments', data: {
        'app_name_label': state.appNameLabel.isEmpty ? 'Evaluated App' : state.appNameLabel,
        'app_category': state.appCategory,
        'submission_token': token,
        'answers': state.answers,
      });
      final assessmentId = assessRes.data['assessment_id'];
      final predRes = await _client.dio.post('/predictions', data: {
        'assessment_id': assessmentId,
        'model_algorithm': state.selectedModelAlgorithm,
      });
      await _client.storage.delete(key: _draftKey);
      final pred = Map<String, dynamic>.from(predRes.data);
      final recs = List<Map<String, dynamic>>.from(pred['recommendations'] ?? []);
      state = state.copyWith(latestPrediction: pred, recommendations: recs, loading: false);
      final isProtective = pred['predicted_label'] == 1;
      _ref.read(liveNotificationProvider.notifier).emit(
            title: isProtective ? 'Privacy assessment completed' : 'Attention: privacy risk detected',
            detail: '${pred['predicted_class_name'] ?? ''} (${pred['model_algorithm'] ?? state.selectedModelAlgorithm})',
            type: isProtective ? LiveEventType.aiComplete : LiveEventType.privacyRisk,
          );
      await loadHistory();
      return pred;
    } catch (e) {
      final msg = ApiErrorMapper.friendlyMessage(e);
      state = state.copyWith(loading: false, error: msg);
      _ref.read(liveNotificationProvider.notifier).emit(
            title: 'AI prediction issue',
            detail: msg,
            type: LiveEventType.authError,
          );
      return null;
    }
  }

  Future<void> loadHistory() async {
    try {
      final res = await _client.dio.get('/assessments/history');
      final list = List<Map<String, dynamic>>.from(res.data['assessments']);
      state = state.copyWith(history: list);
    } catch (_) {}
  }

  Future<void> loadRecommendations() async {
    try {
      final res = await _client.dio.get('/recommendations');
      final list = List<Map<String, dynamic>>.from(res.data['recommendations']);
      state = state.copyWith(recommendations: list);
    } catch (_) {}
  }

  Future<void> toggleRecommendation(String id, bool completed) async {
    try {
      await _client.dio.patch('/recommendations/$id/complete', data: {'is_completed': completed});
      await loadRecommendations();
    } catch (_) {}
  }
}

final assessmentProvider = StateNotifierProvider<AssessmentFlowNotifier, AssessmentFlowState>((ref) {
  return AssessmentFlowNotifier(ref.read(apiClientProvider), ref);
});
