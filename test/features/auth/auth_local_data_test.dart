import 'dart:convert';

import 'package:capiz_connect/core/services/app_preferences.dart';
import 'package:capiz_connect/features/auth/auth_controller.dart';
import 'package:capiz_connect/features/directory/data/directory_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth_gateway.dart';

void main() {
  test(
    'Authentication never clears preferences, favorites, or corrections',
    () async {
      SharedPreferences.setMockInitialValues({
        'settings.theme': 'dark',
        'settings.locale': 'fil',
        'directory.favorites': ['synthetic-contact'],
        'directory.corrections': [
          jsonEncode({
            'id': 'synthetic-draft',
            'contactId': 'synthetic-contact',
            'contactName': 'Synthetic test office',
            'details': 'A local synthetic correction draft.',
            'createdAt': '2026-12-10T00:00:00.000Z',
          }),
        ],
      });
      final gateway = FakeAuthGateway();
      final controller = AuthController(gateway: gateway);
      expect(await controller.requestCode('tester@example.com'), isTrue);
      expect(
        await controller.verifyCode('tester@example.com', '123456'),
        isTrue,
      );
      expect(await controller.signOut(), isTrue);

      final preferences = await AppPreferences.load();
      final store = await DirectoryStore.load(contacts: const []);
      expect(preferences.themeMode, ThemeMode.dark);
      expect(preferences.locale, const Locale('fil'));
      expect(store.favoriteIds, contains('synthetic-contact'));
      expect(store.corrections.single.id, 'synthetic-draft');
      controller.dispose();
      await gateway.dispose();
    },
  );
}
