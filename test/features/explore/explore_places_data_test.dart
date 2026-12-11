import 'package:capiz_connect/features/explore/data/explore_places_data.dart';
import 'package:capiz_connect/features/explore/models/explore_place.dart';
import 'package:capiz_connect/features/geography/data/capiz_areas_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Published places are unique, source-backed, and linked to real areas',
    () {
      expect(explorePlaces, isNotEmpty);
      expect(
        explorePlaces.map((place) => place.id).toSet(),
        hasLength(explorePlaces.length),
      );
      final areaIds = capizAreas.map((area) => area.id).toSet();
      for (final place in explorePlaces) {
        expect(areaIds, contains(place.areaId));
        expect(place.name.trim(), isNotEmpty);
        expect(place.summary.trim(), isNotEmpty);
        expect(place.sourceTitle.trim(), isNotEmpty);
        expect(Uri.parse(place.sourceUrl).scheme, 'https');
        expect(DateTime.tryParse(place.checkedOn), isNotNull);
        expect(place.matches('no-such-place-query', ''), isFalse);
        expect(place.matches(place.name, ''), isTrue);
      }
    },
  );

  test('Roxas City business expansion has verified category scope', () {
    expect(explorePlaces, hasLength(93));
    final businesses = explorePlaces.where(
      (place) =>
          place.category == ExploreCategory.shopping ||
          place.category == ExploreCategory.dining,
    );
    expect(
      businesses.where((place) => place.category == ExploreCategory.shopping),
      hasLength(5),
    );
    expect(
      businesses.where((place) => place.category == ExploreCategory.dining),
      hasLength(11),
    );
    for (final place in businesses) {
      expect(place.areaId, 'roxas-city', reason: place.id);
      expect(place.sourceTitle.trim(), isNotEmpty, reason: place.id);
      expect(Uri.parse(place.sourceUrl).host, isNotEmpty, reason: place.id);
      expect(DateTime.tryParse(place.checkedOn), isNotNull, reason: place.id);
    }
    final carolSquare = explorePlaces.singleWhere(
      (place) => place.id == 'roxas-carol-square-superstar-bazar',
    );
    expect(carolSquare.name, 'Carol Square Plaza & Superstar Bazar');
    expect(
      carolSquare.sourceUrl,
      'https://www.facebook.com/CarolSquarePlazaSuperStarBazar/',
    );
  });

  test('Every Capiz area has at least one source-checked place', () {
    for (final area in capizAreas) {
      expect(
        explorePlaces.any((place) => place.areaId == area.id),
        isTrue,
        reason: area.id,
      );
    }
  });

  test('Requested Roxas and Sapian entries are present', () {
    final ids = explorePlaces.map((place) => place.id).toSet();
    expect(ids, contains('roxas-ruins-of-alcatraz'));
    expect(ids, contains('roxas-sacred-heart-shrine'));
    expect(ids, contains('roxas-the-edge-viewpoint'));
    expect(ids, contains('sapian-bay-mangroves'));
  });

  test('DOT-accredited stays have source-backed details', () {
    final stays = explorePlaces
        .where((place) => place.category == ExploreCategory.stay)
        .toList();
    expect(stays, hasLength(8));
    for (final place in stays) {
      expect(place.location, isNotNull, reason: place.id);
      expect(place.location!.trim(), isNotEmpty, reason: place.id);
      expect(place.sourceUrl, startsWith('https://'), reason: place.id);
    }
    final byId = {for (final place in stays) place.id: place};
    expect(byId['roxas-espacio-verde-resort']?.areaId, 'roxas-city');
    expect(byId['dumalag-caveland-nature-park']?.areaId, 'dumalag');
    expect(byId['sapian-villa-oroceo-resort']?.areaId, 'sapi-an');
    expect(byId['panay-istorya-forest-garden']?.areaId, 'panay');
  });
}
