import 'dart:convert';

class SupabaseConfig {
  const SupabaseConfig._(this.url, this.publishableKey);

  final String url;
  final String publishableKey;

  static SupabaseConfig? fromEnvironment() {
    return parse(
      url: const String.fromEnvironment('SUPABASE_URL'),
      publishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
      legacyAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    );
  }

  static SupabaseConfig? parse({
    String url = '',
    String publishableKey = '',
    String legacyAnonKey = '',
  }) {
    final normalizedUrl = url.trim();
    final normalizedPublishable = publishableKey.trim();
    final normalizedAnon = legacyAnonKey.trim();
    if (normalizedUrl.isEmpty &&
        normalizedPublishable.isEmpty &&
        normalizedAnon.isEmpty) {
      return null;
    }
    if (normalizedUrl.isEmpty ||
        (normalizedPublishable.isEmpty && normalizedAnon.isEmpty)) {
      throw const SupabaseConfigException(
        'Supabase URL and a publishable key must be provided together.',
      );
    }
    final uri = Uri.tryParse(normalizedUrl);
    final localDevelopment =
        uri != null && (uri.host == 'localhost' || uri.host == '127.0.0.1');
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (!(uri.scheme == 'https') &&
            !(localDevelopment && uri.scheme == 'http'))) {
      throw const SupabaseConfigException(
        'Supabase URL must be a valid HTTPS project URL.',
      );
    }
    final key = normalizedPublishable.isNotEmpty
        ? normalizedPublishable
        : normalizedAnon;
    if (key.startsWith('sb_secret_') || _isServiceRoleJwt(key)) {
      throw const SupabaseConfigException(
        'A secret or service-role key cannot be used in the Flutter client.',
      );
    }
    return SupabaseConfig._(normalizedUrl, key);
  }

  static bool _isServiceRoleJwt(String key) {
    final parts = key.split('.');
    if (parts.length != 3) return false;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final decoded = jsonDecode(payload);
      return decoded is Map<String, Object?> &&
          decoded['role'] == 'service_role';
    } on Object {
      return false;
    }
  }
}

class SupabaseConfigException implements Exception {
  const SupabaseConfigException(this.message);

  final String message;
}
