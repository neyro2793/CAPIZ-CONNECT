import 'package:capiz_connect/core/services/app_preferences.dart';
import 'package:capiz_connect/core/services/app_usage_store.dart';
import 'package:capiz_connect/features/auth/auth_controller.dart';
import 'package:capiz_connect/features/directory/data/directory_store.dart';
import 'package:capiz_connect/features/directory/models/directory_contact.dart';
import 'package:capiz_connect/features/suggestions/data/published_content_cache.dart';
import 'package:capiz_connect/features/suggestions/data/published_content_store.dart';
import 'package:capiz_connect/features/suggestions/data/suggestion_repository.dart';
import 'package:capiz_connect/features/suggestions/data/suggestion_store.dart';
import 'package:capiz_connect/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<
  ({
    AppPreferences preferences,
    DirectoryStore directoryStore,
    AppUsageStore usageStore,
    SuggestionStore suggestionStore,
    PublishedContentStore contentStore,
  })
>
pumpTestApp(
  WidgetTester tester, {
  Map<String, Object> initialValues = const {},
  List<DirectoryContact>? contacts,
  AuthController? authController,
  SuggestionRepository? suggestionRepository,
  bool refreshContent = false,
}) async {
  SharedPreferences.setMockInitialValues(initialValues);
  final preferences = await AppPreferences.load();
  final directoryStore = contacts == null
      ? await DirectoryStore.load()
      : await DirectoryStore.load(contacts: contacts);
  final usageStore = await AppUsageStore.load();
  final suggestionStore = await SuggestionStore.load();
  final publishedContentCache = await PublishedContentCache.load();
  final contentStore = PublishedContentStore(
    repository: suggestionRepository,
    cache: publishedContentCache,
    baseContacts: directoryStore.contacts,
  );
  if (refreshContent) {
    await contentStore.refresh();
  }
  await tester.pumpWidget(
    CapizConnectApp(
      preferences: preferences,
      directoryStore: directoryStore,
      usageStore: usageStore,
      authController: authController ?? AuthController.unconfigured(),
      suggestionStore: suggestionStore,
      suggestionRepository: suggestionRepository,
      contentStore: contentStore,
    ),
  );
  await tester.pumpAndSettle();
  return (
    preferences: preferences,
    directoryStore: directoryStore,
    usageStore: usageStore,
    suggestionStore: suggestionStore,
    contentStore: contentStore,
  );
}
