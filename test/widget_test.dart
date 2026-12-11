import 'dart:convert';

import 'package:capiz_connect/core/theme/app_theme.dart';
import 'package:capiz_connect/features/directory/models/directory_contact.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'features/suggestions/fake_suggestion_repository.dart';
import 'test_app.dart';

const _testContacts = [
  DirectoryContact(
    id: 'fixture-government',
    name: 'Fixture Public Office — Not Real',
    agency: 'UI test fixture only',
    category: DirectoryCategory.government,
    municipality: 'Fixturetown',
    websiteUrl: 'https://example.com/government',
    sourceTitle: 'Reserved example-domain fixture',
    sourceUrl: 'https://example.com/government',
    lastVerifiedOn: '2026-12-10',
  ),
  DirectoryContact(
    id: 'fixture-fire',
    name: 'Fixture Fire Service — Not Real',
    agency: 'UI test fixture only',
    category: DirectoryCategory.fire,
    municipality: 'Other Fixture',
    websiteUrl: 'https://example.com/fire',
    sourceTitle: 'Reserved example-domain fixture',
    sourceUrl: 'https://example.com/fire',
    lastVerifiedOn: '2026-12-10',
  ),
];

void main() {
  testWidgets('Home shows working Directory and official-source actions', (
    tester,
  ) async {
    await pumpTestApp(tester, contacts: _testContacts);

    expect(find.text('CAPIZ CONNECT'), findsOneWidget);
    expect(find.text('CAPIZ DIRECTORY'), findsOneWidget);
    expect(find.byKey(const Key('homeSearch')), findsOneWidget);
    expect(find.text('Hospitals & medical services'), findsOneWidget);
    expect(find.byKey(const Key('directoryShortcut')), findsOneWidget);
  });

  testWidgets('Home shows saved-content status from the offline snapshot', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      contacts: _testContacts,
      initialValues: {
        'published_content.snapshot.v1': jsonEncode({
          'savedAt': '2026-12-11T08:00:00Z',
          'records': <Object>[],
        }),
      },
    );

    expect(find.byKey(const Key('contentSyncStatus')), findsOneWidget);
    expect(find.textContaining('Content updated'), findsOneWidget);
    expect(find.byKey(const Key('contentSyncRetry')), findsNothing);
  });

  testWidgets('Home shows an offline status with retry when refresh fails', (
    tester,
  ) async {
    final repository = FakeSuggestionRepository()
      ..publishedError = StateError('Synthetic offline failure');
    await pumpTestApp(
      tester,
      contacts: _testContacts,
      suggestionRepository: repository,
      refreshContent: true,
    );

    expect(find.byKey(const Key('contentSyncStatus')), findsOneWidget);
    expect(find.textContaining('Offline'), findsOneWidget);
    expect(find.byKey(const Key('contentSyncRetry')), findsOneWidget);
  });

  testWidgets('Home search opens global results from every app domain', (
    tester,
  ) async {
    await pumpTestApp(tester, contacts: _testContacts);

    await tester.enterText(find.byKey(const Key('homeSearch')), 'Fixture Fire');
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('globalSearchScreen')), findsOneWidget);
    expect(
      find.byKey(const Key('search-contact-fixture-fire')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('search-contact-fixture-government')),
      findsNothing,
    );
  });

  testWidgets('Directory search and category chips filter test fixtures', (
    tester,
  ) async {
    await pumpTestApp(tester, contacts: _testContacts);

    await tester.ensureVisible(find.byKey(const Key('directoryShortcut')));
    await tester.tap(find.byKey(const Key('directoryShortcut')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('contact-fixture-government')), findsOneWidget);
    expect(find.byKey(const Key('contact-fixture-fire')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('directorySearch')), 'fire');
    await tester.pump();

    expect(find.byKey(const Key('contact-fixture-fire')), findsOneWidget);
    expect(find.byKey(const Key('contact-fixture-government')), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('category-government')));
    await tester.tap(find.byKey(const Key('category-government')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('contact-fixture-government')), findsOneWidget);
    expect(find.byKey(const Key('contact-fixture-fire')), findsNothing);

    await tester.enterText(
      find.byKey(const Key('directorySearch')),
      'no match',
    );
    await tester.pump();
    expect(find.text('No matching contacts'), findsOneWidget);
    expect(find.textContaining('tel:'), findsNothing);
  });

  testWidgets('Municipality selection filters records without resetting', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpTestApp(tester, contacts: _testContacts);

    await tester.ensureVisible(find.byKey(const Key('directoryShortcut')));
    await tester.tap(find.byKey(const Key('directoryShortcut')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('municipality-all')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Other Fixture').last);
    await tester.tap(find.text('Other Fixture').last);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('contact-fixture-fire')), findsOneWidget);
    expect(find.byKey(const Key('contact-fixture-government')), findsNothing);
  });

  testWidgets('Ligtas shows essential contacts and emergency limitations', (
    tester,
  ) async {
    await pumpTestApp(tester, contacts: _testContacts);

    await tester.tap(find.text('Ligtas'));
    await tester.pumpAndSettle();

    expect(find.text('LIGTAS CAPIZ'), findsOneWidget);
    expect(find.text('Essential public contacts'), findsOneWidget);
    expect(find.text('Fixture Fire Service — Not Real'), findsOneWidget);
    expect(find.text('Official resources'), findsOneWidget);
    expect(
      find.textContaining('does not provide emergency response'),
      findsOneWidget,
    );
  });

  testWidgets('Community tab offers barangay browse, offices, and participation', (
    tester,
  ) async {
    await pumpTestApp(tester, contacts: _testContacts);

    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();

    expect(find.text('CAPIZ COMMUNITY'), findsOneWidget);
    expect(find.byKey(const Key('communityBarangaysButton')), findsOneWidget);
    expect(find.byKey(const Key('communitySuggestButton')), findsOneWidget);
    expect(
      find.byKey(const Key('communityMySuggestionsButton')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('community-office-fixture-government')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('community-office-fixture-fire')),
      findsNothing,
    );

    await tester.ensureVisible(find.byKey(const Key('communityBarangaysButton')));
    await tester.tap(find.byKey(const Key('communityBarangaysButton')));
    await tester.pumpAndSettle();
    expect(find.text('Barangay directory'), findsOneWidget);
  });

  testWidgets('Jobs screen lists official career sources and safety guidance', (
    tester,
  ) async {
    await pumpTestApp(tester, contacts: _testContacts);

    await tester.ensureVisible(find.text('JOBS & OPPORTUNITIES'));
    await tester.tap(find.text('JOBS & OPPORTUNITIES'));
    await tester.pumpAndSettle();

    expect(find.text('Official career sources'), findsOneWidget);
    expect(find.text('CSC official job portal'), findsOneWidget);
    expect(find.text('Roxas City HR Corner'), findsOneWidget);
    expect(find.text('Metro Roxas Water District careers'), findsOneWidget);
    expect(find.byKey(const Key('jobsSafetyCard')), findsOneWidget);
    expect(find.text('Apply safely'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('jobsSuggestButton')));
    await tester.tap(find.byKey(const Key('jobsSuggestButton')));
    await tester.pumpAndSettle();
    expect(find.text('Suggest an addition/update'), findsOneWidget);
  });

  testWidgets('Contact details save a favorite and a local correction draft', (
    tester,
  ) async {
    final fixture = await pumpTestApp(tester, contacts: _testContacts);

    await tester.ensureVisible(find.byKey(const Key('directoryShortcut')));
    await tester.tap(find.byKey(const Key('directoryShortcut')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('favorite-fixture-government')),
    );
    await tester.tap(find.byKey(const Key('favorite-fixture-government')));
    await tester.pumpAndSettle();
    expect(fixture.directoryStore.isFavorite('fixture-government'), isTrue);

    await tester.tap(find.byKey(const Key('contact-fixture-government')));
    await tester.pumpAndSettle();
    expect(find.text('Fixture Public Office — Not Real'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('reportCorrection')));
    await tester.tap(find.byKey(const Key('reportCorrection')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('suggestionDetails')),
      'Fixture correction details for local persistence testing only.',
    );
    await tester.ensureVisible(find.byKey(const Key('saveSuggestionLocal')));
    await tester.tap(find.byKey(const Key('saveSuggestionLocal')));
    await tester.pumpAndSettle();

    expect(fixture.suggestionStore.suggestions, hasLength(1));
    expect(
      find.text(
        'Suggestion saved on this device. It has not been transmitted or reviewed.',
      ),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('correctionDraftsButton')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Fixture correction details for local persistence testing only.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Saved & recent lists viewed contacts and live favorites', (
    tester,
  ) async {
    final fixture = await pumpTestApp(tester, contacts: _testContacts);

    await tester.ensureVisible(find.byKey(const Key('directoryShortcut')));
    await tester.tap(find.byKey(const Key('directoryShortcut')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('contact-fixture-government')),
    );
    await tester.tap(find.byKey(const Key('contact-fixture-government')));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(fixture.directoryStore.recentContacts, hasLength(1));

    await tester.tap(find.byKey(const Key('savedContactsButton')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Recently viewed'), findsOneWidget);
    expect(
      find.byKey(const Key('recent-fixture-government')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const Key('saved-favorite-fixture-government')),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved contacts'), findsOneWidget);
    expect(find.byKey(const Key('saved-fixture-government')), findsOneWidget);
    expect(find.byKey(const Key('recent-fixture-government')), findsNothing);
  });

  testWidgets('Correction form validates details and HTTPS source URLs', (
    tester,
  ) async {
    final fixture = await pumpTestApp(tester, contacts: _testContacts);

    await tester.ensureVisible(find.byKey(const Key('directoryShortcut')));
    await tester.tap(find.byKey(const Key('directoryShortcut')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('contact-fixture-government')),
    );
    await tester.tap(find.byKey(const Key('contact-fixture-government')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('reportCorrection')));
    await tester.tap(find.byKey(const Key('reportCorrection')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('saveSuggestionLocal')));
    await tester.tap(find.byKey(const Key('saveSuggestionLocal')));
    await tester.pumpAndSettle();
    expect(find.textContaining('at least 10 characters'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('suggestionDetails')),
      'Fixture correction details with an invalid source URL.',
    );
    await tester.enterText(
      find.byKey(const Key('suggestionSource')),
      'http://example.com/source',
    );
    await tester.ensureVisible(find.byKey(const Key('saveSuggestionLocal')));
    await tester.tap(find.byKey(const Key('saveSuggestionLocal')));
    await tester.pumpAndSettle();
    expect(
      find.text('Use a complete HTTPS URL with a valid host.'),
      findsOneWidget,
    );
    expect(fixture.suggestionStore.suggestions, isEmpty);

    await tester.enterText(
      find.byKey(const Key('suggestionSource')),
      'https://example.com/source',
    );
    await tester.ensureVisible(find.byKey(const Key('saveSuggestionLocal')));
    await tester.tap(find.byKey(const Key('saveSuggestionLocal')));
    await tester.pumpAndSettle();
    expect(fixture.suggestionStore.suggestions, hasLength(1));
  });

  testWidgets('Profile changes locale and theme at the app root', (
    tester,
  ) async {
    await pumpTestApp(tester, contacts: _testContacts);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('locale-en')));
    await tester.tap(find.byKey(const ValueKey('locale-en')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filipino').last);
    await tester.pumpAndSettle();

    expect(find.text('Profile at settings'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('theme-system')));
    await tester.tap(find.byKey(const ValueKey('theme-system')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Madilim').last);
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('fil'));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('Profile selects and saves Civic palette with popup feedback', (
    tester,
  ) async {
    final fixture = await pumpTestApp(tester, contacts: _testContacts);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('palette-ocean')));
    await tester.tap(find.byKey(const ValueKey('palette-ocean')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Civic Green — original').last);
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(fixture.preferences.colorPalette, AppColorPalette.civic);
    expect(app.theme?.colorScheme.primary, AppTheme.brandGreen);
    expect(
      find.text('Color theme updated and saved on this device.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Small-screen About shows mission, Neyro, and legal links', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpTestApp(
      tester,
      contacts: _testContacts,
      initialValues: const {
        'local_usage_app_opens': 7,
        'local_usage_direction_requests': 3,
      },
    );
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('aboutButton')));
    await tester.tap(find.byKey(const Key('aboutButton')));
    await tester.pumpAndSettle();

    expect(find.text('About CAPIZ CONNECT'), findsOneWidget);
    expect(find.byKey(const Key('betaBadge')), findsOneWidget);
    expect(find.text('Version 0.3.0-beta.2'), findsOneWidget);
    expect(
      find.text(
        'A practical local guide for public services, places to visit, and '
        'everyday travel around Capiz—for residents and visitors.',
      ),
      findsOneWidget,
    );
    expect(find.text('Local usage insights'), findsNothing);
    expect(find.text('7'), findsNothing);
    expect(find.text('3'), findsNothing);
    await tester.ensureVisible(find.text('Developed by Neyro'));
    expect(find.text('Developed by Neyro'), findsOneWidget);
    await tester.ensureVisible(find.text('Privacy Policy'));
    expect(find.text('Privacy Policy'), findsOneWidget);
    await tester.ensureVisible(find.text('Terms of Service'));
    expect(find.text('Terms of Service'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Explore trip planning and directions provide useful actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const launcherChannel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    String? launchedUrl;
    messenger.setMockMethodCallHandler(launcherChannel, (call) async {
      if (call.method == 'launch') {
        launchedUrl =
            (call.arguments as Map<Object?, Object?>)['url'] as String;
        return true;
      }
      return false;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(launcherChannel, null),
    );
    final fixture = await pumpTestApp(tester, contacts: const []);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(
      find.text('Seafood Capital. Coastal escapes. Living culture.'),
      findsOneWidget,
    );
    expect(find.textContaining('without guessed coordinates'), findsOneWidget);

    await tester.ensureVisible(find.text('Plan your trip'));
    await tester.tap(find.text('Plan your trip'));
    await tester.pumpAndSettle();
    expect(find.text('Transportation guide'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('directions-dumalag-suhot-cave')),
    );
    await tester.tap(find.byKey(const Key('directions-dumalag-suhot-cave')));
    await tester.pumpAndSettle();

    expect(fixture.usageStore.directionRequests, 1);
    final uri = Uri.parse(launchedUrl!);
    expect(uri.scheme, 'https');
    expect(uri.host, 'www.google.com');
    expect(uri.path, '/maps/dir/');
    expect(uri.queryParameters['api'], '1');
    expect(uri.queryParameters['destination'], 'Suhot Cave, Dumalag, Capiz');
    expect(uri.queryParameters.containsKey('origin'), isFalse);
    expect(find.textContaining('Opening directions.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Small Android viewport opens Directory without layout errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpTestApp(tester, contacts: _testContacts);
    await tester.ensureVisible(find.byKey(const Key('directoryShortcut')));
    await tester.tap(find.byKey(const Key('directoryShortcut')));
    await tester.pumpAndSettle();

    expect(find.text('CAPIZ DIRECTORY'), findsOneWidget);
    expect(find.text('All Capiz'), findsOneWidget);
    expect(find.byKey(const Key('contact-fixture-government')), findsOneWidget);
  });

  testWidgets('Jobs and Barangay routes expose useful module content', (
    tester,
  ) async {
    await pumpTestApp(tester, contacts: _testContacts);

    await tester.ensureVisible(find.text('JOBS & OPPORTUNITIES'));
    await tester.tap(find.text('JOBS & OPPORTUNITIES'));
    await tester.pumpAndSettle();
    expect(find.text('Official career sources'), findsOneWidget);
    expect(find.text('Foundation screen only'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('BARANGAY CONNECT'));
    await tester.tap(find.text('BARANGAY CONNECT'));
    await tester.pumpAndSettle();
    expect(find.text('Barangay directory'), findsOneWidget);
    expect(find.text('Roxas City + 16 municipalities'), findsOneWidget);
    expect(find.byKey(const Key('area-cuartero')), findsOneWidget);
    expect(find.textContaining('barangays'), findsWidgets);
  });

  testWidgets(
    'Area search opens an area and filters barangays by name or code',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpTestApp(tester, contacts: const []);

      await tester.ensureVisible(find.byKey(const Key('viewAllAreas')));
      await tester.tap(find.byKey(const Key('viewAllAreas')));
      await tester.pumpAndSettle();
      expect(find.text('17 areas found'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('areaSearch')), 'Agcabugao');
      await tester.pump();
      expect(find.text('1 areas found'), findsOneWidget);
      expect(find.byKey(const Key('area-cuartero')), findsOneWidget);
      await tester.tap(find.byKey(const Key('area-cuartero')));
      await tester.pumpAndSettle();

      expect(find.text('Barangays (22)'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('barangaySearch')),
        '0601901001',
      );
      await tester.pump();
      expect(find.byKey(const Key('barangay-0601901001')), findsOneWidget);
      expect(find.byKey(const Key('barangay-0601901002')), findsNothing);
      expect(find.text('Agcabugao'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('barangaySearch')),
        'not a barangay',
      );
      await tester.pump();
      expect(find.text('No matching barangays'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Every barangay offers a Google Maps directions action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const launcherChannel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    String? launchedUrl;
    messenger.setMockMethodCallHandler(launcherChannel, (call) async {
      if (call.method == 'launch') {
        launchedUrl =
            (call.arguments as Map<Object?, Object?>)['url'] as String;
        return true;
      }
      return false;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(launcherChannel, null),
    );
    await pumpTestApp(tester, contacts: const []);

    await tester.ensureVisible(find.byKey(const Key('viewAllAreas')));
    await tester.tap(find.byKey(const Key('viewAllAreas')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('areaSearch')), 'Cuartero');
    await tester.pump();
    await tester.tap(find.byKey(const Key('area-cuartero')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Directions open Google Maps'), findsOneWidget);
    final directions = find.byKey(const Key('barangay-directions-0601901001'));
    expect(directions, findsOneWidget);
    await tester.ensureVisible(directions);
    await tester.tap(directions);
    await tester.pumpAndSettle();

    final uri = Uri.parse(launchedUrl!);
    expect(uri.scheme, 'https');
    expect(uri.host, 'www.google.com');
    expect(uri.path, '/maps/search/');
    expect(uri.queryParameters['api'], '1');
    expect(
      uri.queryParameters['query'],
      'Agcabugao, Cuartero, Capiz, Philippines',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Explore combines text, area, and category filters', (
    tester,
  ) async {
    await pumpTestApp(tester, contacts: const []);
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();

    expect(find.text('93 places found'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('exploreSearch')), 'Suhot');
    await tester.pump();
    expect(find.byKey(const Key('place-dumalag-suhot-cave')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('explore-area-all')));
    await tester.tap(find.byKey(const ValueKey('explore-area-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dumalag').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('explore-category-heritage')),
    );
    await tester.tap(find.byKey(const Key('explore-category-heritage')));
    await tester.pumpAndSettle();
    expect(
      find.text('No source-checked places added for this area yet'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('place-dumalag-suhot-cave')), findsNothing);

    await tester.ensureVisible(find.byTooltip('Clear search'));
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('1 place found'), findsOneWidget);
    expect(
      find.byKey(const Key('place-dumalag-st-martin-parish')),
      findsOneWidget,
    );
  });

  testWidgets('Wide layout uses NavigationRail instead of bottom navigation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpTestApp(tester, contacts: _testContacts);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
