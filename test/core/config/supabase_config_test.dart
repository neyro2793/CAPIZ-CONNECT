import 'dart:convert';

import 'package:capiz_connect/core/config/supabase_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Missing configuration keeps accounts unconfigured', () {
    expect(SupabaseConfig.parse(), isNull);
  });

  test(
    'Partial configuration and insecure remote URLs are rejected safely',
    () {
      for (final load in [
        () => SupabaseConfig.parse(url: 'https://example.supabase.co'),
        () => SupabaseConfig.parse(publishableKey: 'sb_publishable_test'),
        () => SupabaseConfig.parse(
          url: 'http://remote.example.com',
          publishableKey: 'sb_publishable_test',
        ),
        () => SupabaseConfig.parse(
          url: 'not-a-url',
          publishableKey: 'sb_publishable_test',
        ),
      ]) {
        expect(load, throwsA(isA<SupabaseConfigException>()));
      }
    },
  );

  test(
    'Publishable, legacy anon, and local-development configuration work',
    () {
      final publishable = SupabaseConfig.parse(
        url: 'https://example.supabase.co',
        publishableKey: 'sb_publishable_test',
      );
      expect(publishable?.publishableKey, 'sb_publishable_test');
      final anon = SupabaseConfig.parse(
        url: 'http://127.0.0.1:54321',
        legacyAnonKey: _jwt('anon'),
      );
      expect(anon?.publishableKey, contains('.eyJ'));
    },
  );

  test('Secret and service-role keys are rejected without leaking values', () {
    for (final key in ['sb_secret_test-value', _jwt('service_role')]) {
      try {
        SupabaseConfig.parse(
          url: 'https://example.supabase.co',
          publishableKey: key,
        );
        fail('Configuration should have been rejected.');
      } on SupabaseConfigException catch (error) {
        expect(error.message, isNot(contains(key)));
        expect(error.message, isNot(contains('test-value')));
      }
    }
  });
}

String _jwt(String role) {
  String encode(Map<String, Object?> value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${encode({'alg': 'HS256', 'typ': 'JWT'})}.${encode({'role': role})}.test-signature';
}
