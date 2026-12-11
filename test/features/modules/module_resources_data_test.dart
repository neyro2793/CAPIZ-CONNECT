import 'package:capiz_connect/features/modules/data/module_resources_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Every published module resource is complete and uses HTTPS', () {
    expect(moduleResources.values.expand((resources) => resources), isNotEmpty);
    for (final entry in moduleResources.entries) {
      for (final resource in entry.value) {
        expect(resource.title.trim(), isNotEmpty);
        expect(resource.description.trim(), isNotEmpty);
        expect(resource.sourceLabel.trim(), isNotEmpty);
        expect(DateTime.tryParse(resource.checkedOn), isNotNull);
        final uri = Uri.tryParse(resource.url);
        expect(uri?.scheme, 'https');
        expect(uri?.host.isNotEmpty, isTrue);
      }
    }
  });
}
