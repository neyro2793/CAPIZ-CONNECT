import 'package:capiz_connect/core/localization/app_localizations.dart';
import 'package:capiz_connect/features/directory/data/directory_store.dart';
import 'package:capiz_connect/features/explore/data/osm_live_places_service.dart';
import 'package:capiz_connect/features/geography/area_detail_screen.dart';
import 'package:capiz_connect/features/geography/data/capiz_areas_data.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLivePlacesSource implements LivePlacesSource {
  _FakeLivePlacesSource({this.fail = false});

  final bool fail;
  String? lastAreaId;
  LivePlaceCategory? lastCategory;
  int calls = 0;

  @override
  Future<List<LivePlace>> search({
    required String areaId,
    required LivePlaceCategory category,
  }) async {
    calls++;
    lastAreaId = areaId;
    lastCategory = category;
    if (fail) {
      throw const LivePlacesUnavailable('Synthetic failure.');
    }
    return [
      LivePlace(
        osmType: 'node',
        osmId: category == LivePlaceCategory.hotel ? 1 : 2,
        name: category == LivePlaceCategory.hotel
            ? 'Synthetic Hotel'
            : 'Synthetic Eatery',
        category: category,
        latitude: 11.5894,
        longitude: 122.7511,
        distanceKm: 0.3,
        address: 'Poblacion, Cuartero',
      ),
    ];
  }
}

Future<void> _pumpArea(WidgetTester tester, LivePlacesSource source) async {
  SharedPreferences.setMockInitialValues({});
  final store = await DirectoryStore.load();
  final area = capizAreas.firstWhere((area) => area.id == 'cuartero');
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: AreaDetailScreen(
        area: area,
        store: store,
        livePlacesSource: source,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('Places to explore'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Area page adds OSM stays and food without hiding bundled places',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1100);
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

      final source = _FakeLivePlacesSource();
      await _pumpArea(tester, source);

      expect(
        find.text('Live community listings (OpenStreetMap)'),
        findsOneWidget,
      );
      expect(find.text('Source-checked places in this area'), findsOneWidget);
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);

      await tester.tap(find.byKey(const Key('live-category-hotel')));
      await tester.pumpAndSettle();
      expect(source.lastAreaId, 'cuartero');
      expect(source.lastCategory, LivePlaceCategory.hotel);
      expect(find.text('Synthetic Hotel'), findsOneWidget);
      expect(find.text('0.3 km'), findsOneWidget);
      expect(find.byKey(const Key('live-place-hotel-node-1')), findsOneWidget);

      final osmButton = find.byKey(const Key('live-osm-node-1'));
      await tester.ensureVisible(osmButton);
      await tester.tap(osmButton);
      await tester.pumpAndSettle();
      expect(launchedUrl, 'https://www.openstreetmap.org/node/1');

      final directions = find.byKey(const Key('live-directions-node-1'));
      await tester.ensureVisible(directions);
      await tester.tap(directions);
      await tester.pumpAndSettle();
      final uri = Uri.parse(launchedUrl!);
      expect(uri.host, 'www.google.com');
      expect(uri.path, '/maps/dir/');
      expect(uri.queryParameters['destination'], '11.5894, 122.7511');

      await tester.ensureVisible(find.byKey(const Key('live-category-food')));
      await tester.tap(find.byKey(const Key('live-category-food')));
      await tester.pumpAndSettle();
      expect(source.lastCategory, LivePlaceCategory.food);
      expect(find.text('Synthetic Eatery'), findsOneWidget);
      expect(find.text('Synthetic Hotel'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('OSM failure keeps the source-checked content available', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final source = _FakeLivePlacesSource(fail: true);
    await _pumpArea(tester, source);

    await tester.tap(find.byKey(const Key('live-category-hotel')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Live community listings are unavailable right now'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Source-checked places in this area'), findsOneWidget);

    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(source.calls, 2);
    expect(tester.takeException(), isNull);
  });
}
