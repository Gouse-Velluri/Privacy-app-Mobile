/// Build-time environment configuration for PrivacyGuard AI.
///
/// Development build:
///   flutter build apk --dart-define=APP_ENV=development --dart-define=API_BASE_URL=http://LOCAL_IP:5000/api/v1
///
/// Production build:
///   flutter build apk --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://YOUR_CLOUD_RUN_URL/api/v1
class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'production');
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://nwolndnxbbrfgqrctzoc.supabase.co',
  );
  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_-1QzJc5fAQETQPqTRqP8qQ_mCp8kpqd',
  );

  static bool get isProduction => appEnv == 'production';

  static void validate() {
    if (apiBaseUrl.trim().isEmpty) {
      throw StateError(
        'API_BASE_URL is not configured. Pass --dart-define=API_BASE_URL=https://your-api-domain/api/v1 when building.',
      );
    }
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      throw StateError('API_BASE_URL is not a valid URL.');
    }
    if (isProduction) {
      final host = uri.host.toLowerCase();
      const forbiddenHosts = {'localhost', '127.0.0.1', '10.0.2.2', '0.0.0.0'};
      if (uri.scheme != 'https') {
        throw StateError('Production builds require an HTTPS API_BASE_URL.');
      }
      if (forbiddenHosts.contains(host) || host.startsWith('10.') || host.startsWith('192.168.')) {
        throw StateError('Production builds must not use a local or private LAN address.');
      }
    }
  }
}
