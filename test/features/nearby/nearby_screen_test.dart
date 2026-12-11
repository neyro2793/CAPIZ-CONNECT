import 'package:capiz_connect/core/localization/app_localizations.dart';
import 'package:capiz_connect/core/services/app_usage_store.dart';
import 'package:capiz_connect/features/directory/data/directory_store.dart';
import 'package:capiz_connect/features/nearby/data/capiz_area_centers.dart';
import 'package:capiz_connect/features/nearby/data/nearby_locator.dart';
import 'package:capiz_connect/features/nearby/nearby_screen.dart';
import 'package:capiz_connect/features/suggestions/data/published_content_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLocator implements NearbyLocator {
  const _FakeLocator(this.outcome);

  final NearbyOutcome outcome;

  @override
  Future<NearbyOutcome> detect() async => outcome;
}

Future<void> _pumpNearby(WidgetTester tester, NearbyOutcome outcome) async {
  SharedPreferences.setMockInitialValues({});
  final directoryStore = await DirectoryStore.load();
  final usageStore = await AppUsageStore.load();
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: NearbyScreen(
        directoryStore: directoryStore,
        usageStore: usageStore,
        contentStore: PublishedContentStore(repository: null),
        locator: _FakeLocator(outcome),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Found location suggests the nearest area and live Maps links', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpNearby(
      tester,
      const NearbyAreaFound(NearestArea(areaId: 'roxas-city', distanceKm: 2.4)),
    );

    expect(find.text('Near me'), findsOneWidget);
    expect(find.text('Suggested area'), findsOneWidget);
    expect(find.text('Roxas City'), findsWidgets);
    expect(find.textContaining('2.4 km'), findsOneWidget);
    expect(find.text('Live listings in Google Maps'), findsOneWidget);
    expect(find.text('Hotels'), findsOneWidget);
    expect(find.text('Restaurants'), findsOneWidget);
    expect(find.text('38 places found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Manual area selection does not claim location was used', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpNearby(
      tester,
      const NearbyAreaFailure(NearbyFailure.permissionDenied),
    );

    expect(
      find.text(
        'Location permission was not granted. You can choose an area below.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('nearby-area-none')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sigma').last);
    await tester.pumpAndSettle();

    expect(find.text('Selected area'), findsOneWidget);
    expect(
      find.text('You selected this area manually. Location is not being used.'),
      findsOneWidget,
    );
    expect(find.textContaining('km from the town center'), findsNothing);
    expect(find.text('2 places found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
