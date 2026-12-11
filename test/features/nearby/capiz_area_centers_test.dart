import 'package:capiz_connect/features/geography/data/capiz_areas_data.dart';
import 'package:capiz_connect/features/nearby/data/capiz_area_centers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Every area has one center and every center maps to a real area', () {
    final areaIds = capizAreas.map((area) => area.id).toSet();
    final centerIds = capizAreaCenters.map((center) => center.areaId).toList();
    expect(centerIds.toSet(), areaIds);
    expect(centerIds, hasLength(centerIds.toSet().length));
  });

  test('Nearest center identifies Capiz towns from their own coordinates', () {
    expect(nearestAreaCenter(11.5894, 122.7511)?.areaId, 'roxas-city');
    expect(nearestAreaCenter(11.4214, 122.6662)?.areaId, 'sigma');
    expect(nearestAreaCenter(11.3428, 122.6714)?.areaId, 'cuartero');
    expect(nearestAreaCenter(11.39444, 122.68583)?.areaId, 'dao');
    expect(nearestAreaCenter(11.2622, 122.5369)?.areaId, 'tapaz');
    expect(nearestAreaCenter(11.4878, 122.9956)?.areaId, 'pilar');
  });

  test('Distances are plausible and zero at the same point', () {
    expect(distanceInKm(11.5, 122.7, 11.5, 122.7), 0);
    final oneDegreeLatitude = distanceInKm(11, 122, 12, 122);
    expect(oneDegreeLatitude, closeTo(111.2, 0.5));
  });
}
