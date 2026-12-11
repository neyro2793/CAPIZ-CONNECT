import 'dart:math' as math;

/// Approximate town-center coordinates for the 17 LGUs of Capiz.
///
/// Retrieved from English Wikipedia/Wikidata on 2026-12-11. They are used only
/// to estimate the nearest area for the optional "Near me" feature and must not
/// be presented as boundary, barangay, or property locations.
const capizAreaCenterSourceTitle =
    'English Wikipedia / Wikidata municipal coordinates';
const capizAreaCenterSourceUrl = 'https://en.wikipedia.org/wiki/Capiz';
const capizAreaCenterCheckedOn = '2026-12-11';

class AreaCenter {
  const AreaCenter({
    required this.areaId,
    required this.latitude,
    required this.longitude,
  });

  final String areaId;
  final double latitude;
  final double longitude;
}

class NearestArea {
  const NearestArea({required this.areaId, required this.distanceKm});

  final String areaId;
  final double distanceKm;
}

const capizAreaCenters = <AreaCenter>[
  AreaCenter(areaId: 'cuartero', latitude: 11.3428, longitude: 122.6714),
  AreaCenter(areaId: 'dao', latitude: 11.39444, longitude: 122.68583),
  AreaCenter(areaId: 'dumalag', latitude: 11.3039, longitude: 122.6214),
  AreaCenter(areaId: 'dumarao', latitude: 11.2631, longitude: 122.6878),
  AreaCenter(areaId: 'ivisan', latitude: 11.52167, longitude: 122.69083),
  AreaCenter(areaId: 'jamindan', latitude: 11.4094, longitude: 122.5103),
  AreaCenter(areaId: 'ma-ayon', latitude: 11.3903, longitude: 122.7828),
  AreaCenter(areaId: 'mambusao', latitude: 11.43, longitude: 122.5953),
  AreaCenter(areaId: 'panay', latitude: 11.5553, longitude: 122.7931),
  AreaCenter(areaId: 'panitan', latitude: 11.4639, longitude: 122.7694),
  AreaCenter(areaId: 'pilar', latitude: 11.4878, longitude: 122.9956),
  AreaCenter(areaId: 'pontevedra', latitude: 11.4833, longitude: 122.8333),
  AreaCenter(areaId: 'president-roxas', latitude: 11.4297, longitude: 122.9247),
  AreaCenter(areaId: 'roxas-city', latitude: 11.5894, longitude: 122.7511),
  AreaCenter(areaId: 'sapi-an', latitude: 11.4939, longitude: 122.6047),
  AreaCenter(areaId: 'sigma', latitude: 11.4214, longitude: 122.6662),
  AreaCenter(areaId: 'tapaz', latitude: 11.2622, longitude: 122.5369),
];

AreaCenter? areaCenterFor(String areaId) {
  for (final center in capizAreaCenters) {
    if (center.areaId == areaId) return center;
  }
  return null;
}

NearestArea? nearestAreaCenter(double latitude, double longitude) {
  NearestArea? nearest;
  for (final center in capizAreaCenters) {
    final distance = distanceInKm(
      latitude,
      longitude,
      center.latitude,
      center.longitude,
    );
    if (nearest == null || distance < nearest.distanceKm) {
      nearest = NearestArea(areaId: center.areaId, distanceKm: distance);
    }
  }
  return nearest;
}

double distanceInKm(
  double startLatitude,
  double startLongitude,
  double endLatitude,
  double endLongitude,
) {
  const earthRadiusKm = 6371.0;
  final dLat = _toRadians(endLatitude - startLatitude);
  final dLon = _toRadians(endLongitude - startLongitude);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_toRadians(startLatitude)) *
          math.cos(_toRadians(endLatitude)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double _toRadians(double degrees) => degrees * math.pi / 180;
