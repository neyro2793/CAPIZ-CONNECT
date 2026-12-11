import 'package:capiz_connect/features/geography/data/capiz_areas_data.dart';
import 'package:capiz_connect/features/geography/models/capiz_area.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PSGC register contains all 17 LGUs and 473 unique barangays', () {
    expect(capizAreas, hasLength(17));
    expect(
      capizAreas.where((area) => area.kind == AreaKind.city),
      hasLength(1),
    );
    expect(capizAreas.map((area) => area.id).toSet(), hasLength(17));
    expect(capizAreas.map((area) => area.code).toSet(), hasLength(17));

    final barangays = capizAreas.expand((area) => area.barangays).toList();
    expect(barangays, hasLength(473));
    expect(barangays.map((barangay) => barangay.code).toSet(), hasLength(473));

    for (final area in capizAreas) {
      expect(area.code, matches(RegExp(r'^06019\d{5}$')));
      expect(area.barangays, isNotEmpty);
      expect(Uri.parse(area.sourceUrl).scheme, 'https');
      expect(DateTime.tryParse(area.checkedOn), isNotNull);
      for (final barangay in area.barangays) {
        expect(barangay.code.startsWith(area.code.substring(0, 7)), isTrue);
        expect(barangay.name.trim(), isNotEmpty);
      }
    }

    final roxas = capizAreas.singleWhere((area) => area.id == 'roxas-city');
    expect(roxas.name, 'Roxas City');
    expect(roxas.officialName, 'City of Roxas');
    expect(roxas.matches('City of Roxas'), isTrue);
  });

  test('Every LGU has the official PSGC barangay count', () {
    const expected = <String, int>{
      'cuartero': 22,
      'dao': 20,
      'dumalag': 19,
      'dumarao': 33,
      'ivisan': 15,
      'jamindan': 30,
      'ma-ayon': 32,
      'mambusao': 26,
      'panay': 42,
      'panitan': 26,
      'pilar': 24,
      'pontevedra': 26,
      'president-roxas': 22,
      'roxas-city': 47,
      'sapi-an': 10,
      'sigma': 21,
      'tapaz': 58,
    };
    expect({
      for (final area in capizAreas) area.id: area.barangays.length,
    }, expected);
  });
}
