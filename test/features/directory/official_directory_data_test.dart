import 'package:capiz_connect/features/directory/data/official_directory_data.dart';
import 'package:capiz_connect/features/directory/models/directory_contact.dart';
import 'package:capiz_connect/features/geography/data/capiz_areas_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Bundled public records are nonempty, unique, and source-backed', () {
    expect(officialDirectoryContacts, isNotEmpty);
    final ids = officialDirectoryContacts.map((contact) => contact.id).toSet();
    expect(ids, hasLength(officialDirectoryContacts.length));

    for (final contact in officialDirectoryContacts) {
      expect(contact.id.trim(), isNotEmpty);
      expect(contact.name.trim(), isNotEmpty);
      expect(contact.agency.trim(), isNotEmpty);
      expect(contact.municipality.trim(), isNotEmpty);
      expect(contact.sourceTitle.trim(), isNotEmpty);
      expect(DateTime.tryParse(contact.lastVerifiedOn), isNotNull);
      final source = Uri.tryParse(contact.sourceUrl);
      expect(source?.scheme, 'https');
      expect(source?.host.isNotEmpty, isTrue);
      expect(
        contact.phoneNumbers.isNotEmpty ||
            contact.emailAddresses.isNotEmpty ||
            contact.websiteUrl != null ||
            contact.socialUrl != null,
        isTrue,
        reason: '${contact.id} needs a usable public channel or official link.',
      );
      for (final channel in [
        ...contact.phoneNumbers,
        ...contact.emailAddresses,
      ]) {
        expect(channel.value.trim(), isNotEmpty);
        expect(channel.label.trim(), isNotEmpty);
      }
    }
  });

  test('Every category is populated and medical coverage spans all LGUs', () {
    for (final category in DirectoryCategory.values) {
      expect(
        officialDirectoryContacts.where(
          (contact) => contact.category == category,
        ),
        isNotEmpty,
        reason: '${category.name} should contain source-backed public records.',
      );
    }

    final medicalAreaIds = officialDirectoryContacts
        .where((contact) => contact.category == DirectoryCategory.hospitals)
        .map((contact) => contact.areaId)
        .whereType<String>()
        .toSet();
    expect(
      medicalAreaIds,
      containsAll(capizAreas.map((area) => area.id)),
      reason: 'Every LGU needs at least one source-backed medical facility.',
    );
  });

  test('Bundled records use authoritative LGU names and valid area IDs', () {
    final areasById = {for (final area in capizAreas) area.id: area};
    final municipalityNames = capizAreas.map((area) => area.name).toSet();

    for (final contact in officialDirectoryContacts) {
      expect(
        contact.municipality == 'Capiz' ||
            municipalityNames.contains(contact.municipality),
        isTrue,
        reason: '${contact.id} has a non-authoritative municipality name.',
      );
      final areaId = contact.areaId;
      if (areaId == null) continue;
      final area = areasById[areaId];
      expect(area, isNotNull, reason: '${contact.id} has an unknown area ID.');
      expect(
        area!.name,
        contact.municipality,
        reason: '${contact.id} has a mismatched area ID and municipality.',
      );
    }
  });
}
