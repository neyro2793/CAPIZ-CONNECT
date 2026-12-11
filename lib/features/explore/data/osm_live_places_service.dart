import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../nearby/data/capiz_area_centers.dart';

const osmCopyrightUrl = 'https://www.openstreetmap.org/copyright';
const osmDataCheckedOn = '2026-12-11';

enum LivePlaceCategory { hotel, food }

class LivePlace {
  const LivePlace({
    required this.osmType,
    required this.osmId,
    required this.name,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    this.address,
  });

  final String osmType;
  final int osmId;
  final String name;
  final LivePlaceCategory category;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final String? address;

  String get osmUrl => 'https://www.openstreetmap.org/$osmType/$osmId';

  String get id => '$osmType-$osmId';
}

abstract class LivePlacesSource {
  Future<List<LivePlace>> search({
    required String areaId,
    required LivePlaceCategory category,
  });
}

class LivePlacesUnavailable implements Exception {
  const LivePlacesUnavailable(this.message);

  final String message;

  @override
  String toString() => 'LivePlacesUnavailable: $message';
}

class OsmLivePlacesService implements LivePlacesSource {
  OsmLivePlacesService({http.Client? client, Uri? endpoint})
    : _client = client ?? http.Client(),
      _endpoint = endpoint ?? Uri.parse('https://photon.komoot.io/api/');

  // Photon returns 403 for the default `Dart/... (dart:io)` agent.
  static const _headers = {
    'Accept': 'application/json',
    'User-Agent': 'CapizConnect/0.3.0-beta.2 (Flutter; local public-service guide)',
  };

  final http.Client _client;
  final Uri _endpoint;
  final Map<String, _CachedPlaces> _cache = {};
  DateTime? _lastRequestAt;

  static const _cacheTtl = Duration(minutes: 10);
  static const _requestSpacing = Duration(milliseconds: 1100);
  static const _requestTimeout = Duration(seconds: 20);
  static const _maxResults = 20;

  static const _queries = <LivePlaceCategory, List<String>>{
    LivePlaceCategory.hotel: ['hotel', 'resort'],
    LivePlaceCategory.food: ['restaurant', 'cafe'],
  };

  static const _stayValues = {
    'hotel',
    'guest_house',
    'hostel',
    'resort',
    'apartment',
    'motel',
    'chalet',
  };
  static const _stayLeisureValues = {'resort', 'beach_resort'};
  static const _foodValues = {'restaurant', 'cafe', 'fast_food', 'food_court'};

  @override
  Future<List<LivePlace>> search({
    required String areaId,
    required LivePlaceCategory category,
  }) async {
    final center = areaCenterFor(areaId);
    if (center == null) {
      throw const LivePlacesUnavailable('No town-center reference.');
    }
    final cacheKey = '$areaId|${category.name}';
    final cached = _cache[cacheKey];
    if (cached != null && cached.expiresAt.isAfter(DateTime.now())) {
      return cached.places;
    }

    final places = <String, LivePlace>{};
    var successes = 0;
    Object? lastError;
    for (final term in _queries[category]!) {
      try {
        await _waitForSlot();
        final response = await _client
            .get(_buildUri(term, center), headers: _headers)
            .timeout(_requestTimeout);
        if (response.statusCode != 200) {
          lastError = LivePlacesUnavailable(
            'HTTP ${response.statusCode} from OpenStreetMap search.',
          );
          continue;
        }
        successes++;
        for (final place in parsePhotonPlaces(
          response.body,
          category: category,
          originLatitude: center.latitude,
          originLongitude: center.longitude,
        )) {
          places.putIfAbsent(place.id, () => place);
        }
      } on Exception catch (error) {
        lastError = error;
      }
    }
    if (successes == 0) {
      throw LivePlacesUnavailable('$lastError');
    }

    final results = places.values.toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    final limited = results.take(_maxResults).toList(growable: false);
    _cache[cacheKey] = _CachedPlaces(
      expiresAt: DateTime.now().add(_cacheTtl),
      places: limited,
    );
    return limited;
  }

  Uri _buildUri(String term, AreaCenter center) {
    const spanLatitude = 0.16;
    const spanLongitude = 0.18;
    final bbox = [
      (center.longitude - spanLongitude).toStringAsFixed(4),
      (center.latitude - spanLatitude).toStringAsFixed(4),
      (center.longitude + spanLongitude).toStringAsFixed(4),
      (center.latitude + spanLatitude).toStringAsFixed(4),
    ].join(',');
    return _endpoint.replace(
      queryParameters: {
        'q': term,
        'lat': center.latitude.toStringAsFixed(5),
        'lon': center.longitude.toStringAsFixed(5),
        'bbox': bbox,
        'limit': '30',
        'lang': 'en',
      },
    );
  }

  Future<void> _waitForSlot() async {
    final last = _lastRequestAt;
    if (last != null) {
      final elapsed = DateTime.now().difference(last);
      if (elapsed < _requestSpacing) {
        await Future<void>.delayed(_requestSpacing - elapsed);
      }
    }
    _lastRequestAt = DateTime.now();
  }

  void close() => _client.close();
}

class _CachedPlaces {
  const _CachedPlaces({required this.expiresAt, required this.places});

  final DateTime expiresAt;
  final List<LivePlace> places;
}

/// Parses Photon/OpenStreetMap results into places near [originLatitude], [originLongitude].
///
/// Only named lodging or food features within 15 km of the area center are
/// kept. The result is community-mapped data, not a verified business feed.
List<LivePlace> parsePhotonPlaces(
  String responseBody, {
  required LivePlaceCategory category,
  required double originLatitude,
  required double originLongitude,
}) {
  final decoded = jsonDecode(responseBody);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Unexpected search response.');
  }
  final features = decoded['features'];
  if (features is! List) return const [];

  final places = <String, LivePlace>{};
  for (final feature in features) {
    if (feature is! Map<String, dynamic>) continue;
    final properties = feature['properties'];
    final geometry = feature['geometry'];
    if (properties is! Map<String, dynamic> ||
        geometry is! Map<String, dynamic>) {
      continue;
    }
    final coordinates = geometry['coordinates'];
    if (coordinates is! List || coordinates.length < 2) continue;
    final longitude = _toDouble(coordinates[0]);
    final latitude = _toDouble(coordinates[1]);
    if (latitude == null || longitude == null) continue;

    final name = (properties['name'] as String?)?.trim();
    if (name == null || name.isEmpty) continue;

    final osmKey = properties['osm_key'] as String?;
    final osmValue = properties['osm_value'] as String?;
    if (!_matchesCategory(category, osmKey, osmValue)) continue;

    final osmType = _osmType(properties['osm_type']);
    final osmId = _toInt(properties['osm_id']);
    if (osmType == null || osmId == null) continue;

    final distanceKm = distanceInKm(
      originLatitude,
      originLongitude,
      latitude,
      longitude,
    );
    if (distanceKm > 15.0) continue;

    final place = LivePlace(
      osmType: osmType,
      osmId: osmId,
      name: name,
      category: category,
      latitude: latitude,
      longitude: longitude,
      distanceKm: distanceKm,
      address: _buildAddress(properties),
    );
    places.putIfAbsent(place.id, () => place);
  }
  return places.values.toList(growable: false);
}

bool _matchesCategory(
  LivePlaceCategory category,
  String? osmKey,
  String? osmValue,
) {
  if (osmValue == null) return false;
  switch (category) {
    case LivePlaceCategory.hotel:
      return (osmKey == 'tourism' &&
              OsmLivePlacesService._stayValues.contains(osmValue)) ||
          (osmKey == 'leisure' &&
              OsmLivePlacesService._stayLeisureValues.contains(osmValue));
    case LivePlaceCategory.food:
      return osmKey == 'amenity' &&
          OsmLivePlacesService._foodValues.contains(osmValue);
  }
}

String? _buildAddress(Map<String, dynamic> properties) {
  final parts = <String>[];
  void add(Object? value) {
    if (value is! String) return;
    final text = value.trim();
    if (text.isEmpty || parts.contains(text)) return;
    parts.add(text);
  }

  add(properties['housenumber']);
  add(properties['street']);
  add(properties['district']);
  add(properties['locality']);
  add(properties['city']);
  return parts.isEmpty ? null : parts.join(', ');
}

String? _osmType(Object? value) {
  switch (value) {
    case 'N':
      return 'node';
    case 'W':
      return 'way';
    case 'R':
      return 'relation';
  }
  return null;
}

double? _toDouble(Object? value) =>
    value is num ? value.toDouble() : double.tryParse('$value');

int? _toInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value');
}
