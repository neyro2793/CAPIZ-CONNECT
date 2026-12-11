import 'package:capiz_connect/core/localization/app_localizations.dart';
import 'package:capiz_connect/features/directory/data/directory_store.dart';
import 'package:capiz_connect/features/directory/models/directory_contact.dart';
import 'package:capiz_connect/features/geography/data/capiz_areas_data.dart';
import 'package:capiz_connect/features/transport/data/transport_data.dart';
import 'package:capiz_connect/features/transport/models/transport_option.dart';
import 'package:capiz_connect/features/transport/transport_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _options = [
  TransportOption(
    id: 'fixture-roxas-dao',
    origin: 'Fixture Roxas',
    destination: 'Fixture Dao',
    originAreaId: 'roxas-city',
    destinationAreaId: 'dao',
    mode: TransportMode.jeepney,
    boardingPoint: 'Fixture terminal only',
    fare: 'Fixture fare — not a real price',
    schedule: 'Fixture schedule — not a real timetable',
    sourceTitle: 'Reserved example-domain fixture',
    sourceUrl: 'https://example.com/roxas-dao',
    checkedOn: '2026-12-10',
  ),
  TransportOption(
    id: 'fixture-roxas-iloilo',
    origin: 'Fixture Roxas',
    destination: 'Fixture Iloilo',
    originAreaId: 'roxas-city',
    mode: TransportMode.bus,
    boardingPoint: 'Fixture bus terminal only',
    sourceTitle: 'Reserved example-domain fixture',
    sourceUrl: 'https://example.com/roxas-iloilo',
    checkedOn: '2026-12-10',
  ),
];

void main() {
  testWidgets('Transport guide filters routes and keeps unknowns explicit', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: TransportScreen(options: _options),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 transport options found'), findsOneWidget);
    expect(find.text('Fixture fare — not a real price'), findsOneWidget);
    expect(
      find.text(
        'No public fare found in the checked source; confirm before travel.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const Key('transportSearch')), 'Dao');
    await tester.pump();
    expect(
      find.byKey(const Key('transport-option-fixture-roxas-dao')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('transport-option-fixture-roxas-iloilo')),
      findsNothing,
    );

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('transport-area-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dao').last);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('transport-option-fixture-roxas-dao')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('transport-option-fixture-roxas-iloilo')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(
      find.byKey(const Key('modeFilter-jeepney')),
    );
    await tester.tap(find.byKey(const Key('modeFilter-jeepney')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('transport-option-fixture-roxas-dao')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('transport-option-fixture-roxas-iloilo')),
      findsNothing,
    );
    expect(find.text('1 transport options found'), findsOneWidget);
  });

  testWidgets('Transport guide links source-checked travel facilities', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = await DirectoryStore.load(
      contacts: const [
        DirectoryContact(
          id: 'fixture-terminal',
          name: 'Fixture Integrated Terminal',
          agency: 'Fixture transport agency',
          category: DirectoryCategory.transportation,
          municipality: 'Roxas City',
          address: 'Fixture address only',
          sourceTitle: 'Reserved example-domain fixture',
          sourceUrl: 'https://example.com/terminal',
          lastVerifiedOn: '2026-12-10',
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: TransportScreen(options: _options, directoryStore: store),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Terminals & transport offices'), findsOneWidget);
    expect(
      find.byKey(const Key('transport-facility-fixture-terminal')),
      findsOneWidget,
    );
  });

  test('Bundled transport routes are unique, sourced, and area-valid', () {
    expect(transportOptions, isNotEmpty);
    expect(
      transportOptions.map((option) => option.id).toSet(),
      hasLength(transportOptions.length),
    );
    final areaIds = capizAreas.map((area) => area.id).toSet();

    for (final option in transportOptions) {
      expect(option.id.trim(), isNotEmpty);
      expect(option.origin.trim(), isNotEmpty);
      expect(option.destination.trim(), isNotEmpty);
      expect(option.boardingPoint.trim(), isNotEmpty);
      expect(option.sourceTitle.trim(), isNotEmpty);
      expect(DateTime.tryParse(option.checkedOn), isNotNull);
      expect(option.fare?.trim(), isNot(''));
      expect(option.schedule?.trim(), isNot(''));
      final source = Uri.tryParse(option.sourceUrl);
      expect(source?.scheme, 'https');
      expect(source?.host.isNotEmpty, isTrue);
      if (option.originAreaId != null) {
        expect(areaIds, contains(option.originAreaId));
      }
      if (option.destinationAreaId != null) {
        expect(areaIds, contains(option.destinationAreaId));
      }
    }
  });
}
