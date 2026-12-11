import 'package:capiz_connect/features/directory/data/directory_store.dart';
import 'package:capiz_connect/features/directory/models/directory_contact.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const contact = DirectoryContact(
    id: 'test-record',
    name: 'Unmistakably fictional test office',
    agency: 'Test fixture only',
    category: DirectoryCategory.government,
    municipality: 'Test fixture',
    sourceTitle: 'Test fixture',
    sourceUrl: 'https://example.com',
    lastVerifiedOn: '2026-12-10',
  );

  test('Favorites persist across store instances', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await DirectoryStore.load();

    expect(store.isFavorite(contact.id), isFalse);
    await store.toggleFavorite(contact.id);
    expect(store.isFavorite(contact.id), isTrue);

    final restored = await DirectoryStore.load();
    expect(restored.isFavorite(contact.id), isTrue);
    await restored.toggleFavorite(contact.id);
    expect(restored.isFavorite(contact.id), isFalse);
  });

  test('Correction drafts are saved locally and can be deleted', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await DirectoryStore.load();
    var notifications = 0;
    store.addListener(() => notifications++);

    await store.addCorrection(
      contact: contact,
      details: 'A test correction containing no real-world contact data.',
      sourceUrl: 'https://example.com/source',
    );

    expect(store.corrections, hasLength(1));
    expect(store.corrections.single.contactId, contact.id);
    expect(store.corrections.single.sourceUrl, 'https://example.com/source');
    expect(notifications, 1);

    final restored = await DirectoryStore.load();
    expect(restored.corrections, hasLength(1));
    await restored.deleteCorrection(store.corrections.single.id);
    expect(restored.corrections, isEmpty);
  });

  test('Malformed stored correction entries are ignored', () async {
    SharedPreferences.setMockInitialValues({
      'directory.corrections': ['not-json', '{"id":1}'],
    });

    final store = await DirectoryStore.load();
    expect(store.corrections, isEmpty);
  });

  test('Recently viewed contacts persist, move to front, and cap at 12', () async {
    SharedPreferences.setMockInitialValues({});
    final contacts = [
      for (var index = 0; index < 15; index++)
        DirectoryContact(
          id: 'recent-$index',
          name: 'Recent fixture $index',
          agency: 'Test fixture only',
          category: DirectoryCategory.government,
          municipality: 'Test fixture',
          sourceTitle: 'Test fixture',
          sourceUrl: 'https://example.com/$index',
          lastVerifiedOn: '2026-12-10',
        ),
    ];
    final store = await DirectoryStore.load(contacts: contacts);

    for (var index = 0; index < 15; index++) {
      await store.recordView('recent-$index');
    }

    expect(store.recentContacts, hasLength(12));
    expect(store.recentContacts.first.id, 'recent-14');
    expect(store.recentContacts.last.id, 'recent-3');

    await store.recordView('recent-5');
    expect(store.recentContacts.first.id, 'recent-5');
    expect(store.recentContacts, hasLength(12));

    final restored = await DirectoryStore.load(contacts: contacts);
    expect(restored.recentContacts.first.id, 'recent-5');
    expect(restored.recentContacts, hasLength(12));
    expect(
      restored.recentContacts.map((contact) => contact.id).toSet(),
      hasLength(12),
    );
  });

  test('Unknown recent ids and views are ignored', () async {
    SharedPreferences.setMockInitialValues({
      'directory.recent': ['ghost-contact'],
    });
    final store = await DirectoryStore.load(contacts: [contact]);

    expect(store.recentContacts, isEmpty);
    await store.recordView('ghost-contact');
    expect(store.recentContacts, isEmpty);
  });
}
