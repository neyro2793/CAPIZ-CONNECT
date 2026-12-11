import 'package:capiz_connect/features/explore/data/osm_live_places_service.dart';
import 'package:flutter_test/flutter_test.dart';

const _sample = '''
{
  "type": "FeatureCollection",
  "features": [
    {
      "type": "Feature",
      "properties": {
        "osm_type": "N",
        "osm_id": 101,
        "name": "Test Hotel",
        "osm_key": "tourism",
        "osm_value": "hotel",
        "housenumber": "12",
        "street": "Main Street",
        "district": "Poblacion",
        "city": "Cuartero",
        "state": "Capiz",
        "country": "Philippines"
      },
      "geometry": {"type": "Point", "coordinates": [122.7511, 11.5894]}
    },
    {
      "type": "Feature",
      "properties": {
        "osm_type": "N",
        "osm_id": 101,
        "name": "Test Hotel duplicate",
        "osm_key": "tourism",
        "osm_value": "hotel"
      },
      "geometry": {"type": "Point", "coordinates": [122.7511, 11.5894]}
    },
    {
      "type": "Feature",
      "properties": {
        "osm_type": "W",
        "osm_id": 202,
        "name": "Test Resort",
        "osm_key": "leisure",
        "osm_value": "beach_resort",
        "city": "Cuartero"
      },
      "geometry": {"type": "Point", "coordinates": [122.76, 11.59]}
    },
    {
      "type": "Feature",
      "properties": {
        "osm_type": "N",
        "osm_id": 303,
        "name": "Far Hotel",
        "osm_key": "tourism",
        "osm_value": "hotel"
      },
      "geometry": {"type": "Point", "coordinates": [122.7511, 12.05]}
    },
    {
      "type": "Feature",
      "properties": {
        "osm_type": "N",
        "osm_id": 404,
        "name": "Building Only",
        "osm_key": "building",
        "osm_value": "yes"
      },
      "geometry": {"type": "Point", "coordinates": [122.7511, 11.5894]}
    },
    {
      "type": "Feature",
      "properties": {
        "osm_type": "N",
        "osm_id": 505,
        "name": "",
        "osm_key": "tourism",
        "osm_value": "hotel"
      },
      "geometry": {"type": "Point", "coordinates": [122.7511, 11.5894]}
    },
    {
      "type": "Feature",
      "properties": {
        "osm_type": "N",
        "osm_id": 606,
        "name": "Test Cafe",
        "osm_key": "amenity",
        "osm_value": "cafe",
        "street": "Rizal Street",
        "city": "Cuartero"
      },
      "geometry": {"type": "Point", "coordinates": [122.75, 11.59]}
    }
  ]
}
''';

void main() {
  test(
    'Parses nearby stays and drops duplicates, far places, and buildings',
    () {
      final stays = parsePhotonPlaces(
        _sample,
        category: LivePlaceCategory.hotel,
        originLatitude: 11.5894,
        originLongitude: 122.7511,
      );

      expect(stays.map((place) => place.id), ['node-101', 'way-202']);
      final hotel = stays.first;
      expect(hotel.name, 'Test Hotel');
      expect(hotel.osmUrl, 'https://www.openstreetmap.org/node/101');
      expect(hotel.address, '12, Main Street, Poblacion, Cuartero');
      expect(hotel.distanceKm, lessThan(1));
      expect(
        stays.where((place) => place.id == 'way-202').single.distanceKm,
        lessThan(2),
      );
      expect(stays.any((place) => place.id == 'node-303'), isFalse);
      expect(stays.any((place) => place.id == 'node-404'), isFalse);
      expect(stays.any((place) => place.id == 'node-505'), isFalse);
    },
  );

  test('Parses only food amenities for the food category', () {
    final food = parsePhotonPlaces(
      _sample,
      category: LivePlaceCategory.food,
      originLatitude: 11.5894,
      originLongitude: 122.7511,
    );

    expect(food.map((place) => place.id), ['node-606']);
    expect(food.single.name, 'Test Cafe');
    expect(food.single.address, 'Rizal Street, Cuartero');
  });

  test('Rejects a malformed search response', () {
    expect(
      () => parsePhotonPlaces(
        '[]',
        category: LivePlaceCategory.hotel,
        originLatitude: 11.5894,
        originLongitude: 122.7511,
      ),
      throwsFormatException,
    );
  });
}
