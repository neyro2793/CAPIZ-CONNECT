import 'package:capiz_connect/features/directory/models/directory_contact.dart';
import 'package:capiz_connect/features/explore/models/explore_place.dart';
import 'package:capiz_connect/features/suggestions/data/published_content_cache.dart';
import 'package:capiz_connect/features/suggestions/data/published_content_codec.dart';
import 'package:capiz_connect/features/suggestions/data/published_content_store.dart';
import 'package:capiz_connect/features/suggestions/data/suggestion_repository.dart';
import 'package:capiz_connect/features/suggestions/models/content_suggestion.dart';
import 'package:capiz_connect/features/transport/models/transport_option.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_suggestion_repository.dart';

void main() {
  test('Published codecs round-trip supported content types', () {
    final contact = PublishedContentCodec.parseDirectory(
      PublishedContentCodec.directory(_contact),
    );
    expect(contact?.name, _contact.name);
    expect(contact?.phoneNumbers.single.value, '0000-fixture');
    expect(contact?.verification, DirectoryVerification.needsUpdating);

    final option = PublishedContentCodec.parseTransport(
      PublishedContentCodec.transport(_option),
    );
    expect(option?.destination, 'Fixture destination');
    expect(option?.mode, TransportMode.van);

    final place = PublishedContentCodec.parseExplore(
      PublishedContentCodec.explore(_place),
    );
    expect(place?.category, ExploreCategory.dining);
    expect(place?.openingHours, 'Fixture hours only');
    expect(place?.phoneNumbers, ['0000-fixture']);
  });

  test('Published codecs reject unsafe sources and malformed channels', () {
    final contact = PublishedContentCodec.directory(_contact);
    expect(
      PublishedContentCodec.parseDirectory({
        ...contact,
        'sourceUrl': 'http://example.com/source',
      }),
      isNull,
    );
    expect(
      PublishedContentCodec.parseDirectory({
        ...contact,
        'phoneNumbers': const ['not-a-channel'],
      }),
      isNull,
    );
    expect(
      PublishedContentCodec.parseTransport({
        ...PublishedContentCodec.transport(_option),
        'mode': 'unsupported',
      }),
      isNull,
    );
    expect(
      PublishedContentCodec.parseExplore({
        ...PublishedContentCodec.explore(_place),
        'phoneNumbers': const [123],
      }),
      isNull,
    );
  });

  test('Shopping and dining publications are limited to Roxas City', () {
    final payload = PublishedContentCodec.explore(_place);
    expect(PublishedContentCodec.parseExplore(payload), isNotNull);
    for (final category in [ExploreCategory.shopping, ExploreCategory.dining]) {
      expect(
        PublishedContentCodec.parseExplore({
          ...payload,
          'category': category.name,
          'areaId': 'dao',
        }),
        isNull,
      );
    }
    expect(
      PublishedContentCodec.parseExplore({
        ...payload,
        'category': ExploreCategory.nature.name,
        'areaId': 'dao',
      }),
      isNotNull,
    );
  });

  test(
    'Published records add and replace bundled content by stable ID',
    () async {
      final replacement = ExplorePlace(
        id: _place.id,
        areaId: _place.areaId,
        name: 'Reviewed fixture name',
        category: _place.category,
        summary: 'Reviewed synthetic summary.',
        sourceTitle: _place.sourceTitle,
        sourceUrl: _place.sourceUrl,
        checkedOn: _place.checkedOn,
      );
      final repository = FakeSuggestionRepository(
        published: [
          PublishedContentRecord(
            type: SuggestionModule.explore,
            key: replacement.id,
            payload: PublishedContentCodec.explore(replacement),
          ),
          PublishedContentRecord(
            type: SuggestionModule.explore,
            key: 'new-fixture-shop',
            payload: PublishedContentCodec.explore(_shop),
          ),
          PublishedContentRecord(
            type: SuggestionModule.directory,
            key: _contact.id,
            payload: PublishedContentCodec.directory(_contact),
          ),
          PublishedContentRecord(
            type: SuggestionModule.transport,
            key: _option.id,
            payload: PublishedContentCodec.transport(_option),
          ),
        ],
      );
      final store = PublishedContentStore(
        repository: repository,
        baseContacts: const [],
        baseOptions: const [],
        basePlaces: [_place],
      );
      expect(await store.refresh(), isTrue);
      expect(store.places, hasLength(2));
      expect(
        store.places.singleWhere((item) => item.id == _place.id).name,
        'Reviewed fixture name',
      );
      expect(store.places.map((item) => item.id), contains(_shop.id));
      expect(store.contacts.single.id, _contact.id);
      expect(store.options.single.id, _option.id);
      expect(store.loadFailed, isFalse);
      expect(store.isLoading, isFalse);
    },
  );

  test('Invalid overlays and fetch failures retain bundled content', () async {
    final repository = FakeSuggestionRepository(
      published: [
        PublishedContentRecord(
          type: SuggestionModule.explore,
          key: 'wrong-key',
          payload: PublishedContentCodec.explore(_shop),
        ),
        PublishedContentRecord(
          type: SuggestionModule.explore,
          key: 'malformed-place',
          payload: const {'id': 'malformed-place'},
        ),
      ],
    );
    final store = PublishedContentStore(
      repository: repository,
      baseContacts: const [],
      baseOptions: const [],
      basePlaces: [_place],
    );
    expect(await store.refresh(), isTrue);
    expect(store.places.map((item) => item.id), [_place.id]);

    repository.publishedError = StateError('Synthetic fetch failure');
    expect(await store.refresh(), isFalse);
    expect(store.loadFailed, isTrue);
    expect(store.isLoading, isFalse);
    expect(store.places.map((item) => item.id), [_place.id]);
    expect(store.isRemoteConfigured, isTrue);
  });

  test('Saved snapshot restores published content while offline', () async {
    SharedPreferences.setMockInitialValues({});
    final onlineRepository = FakeSuggestionRepository(
      published: [
        PublishedContentRecord(
          type: SuggestionModule.explore,
          key: _shop.id,
          payload: PublishedContentCodec.explore(_shop),
        ),
      ],
    );
    final onlineStore = PublishedContentStore(
      repository: onlineRepository,
      cache: await PublishedContentCache.load(),
      baseContacts: const [],
      baseOptions: const [],
      basePlaces: const [],
    );
    expect(onlineStore.lastSyncedAt, isNull);
    expect(await onlineStore.refresh(), isTrue);
    expect(onlineStore.places.single.id, _shop.id);
    expect(onlineStore.lastSyncedAt, isNotNull);

    final offlineRepository = FakeSuggestionRepository()
      ..publishedError = StateError('Synthetic offline failure');
    final restoredStore = PublishedContentStore(
      repository: offlineRepository,
      cache: await PublishedContentCache.load(),
      baseContacts: const [],
      baseOptions: const [],
      basePlaces: const [],
    );
    expect(restoredStore.places.single.id, _shop.id);
    expect(restoredStore.lastSyncedAt, isNotNull);
    expect(await restoredStore.refresh(), isFalse);
    expect(restoredStore.loadFailed, isTrue);
    expect(restoredStore.places.single.id, _shop.id);
  });

  test('Malformed cached snapshots are ignored', () async {
    SharedPreferences.setMockInitialValues({
      'published_content.snapshot.v1': 'not-json',
    });
    expect((await PublishedContentCache.load()).read(), isNull);

    SharedPreferences.setMockInitialValues({
      'published_content.snapshot.v1': '{"savedAt":"yesterday","records":[]}',
    });
    expect((await PublishedContentCache.load()).read(), isNull);
  });
}

const _contact = DirectoryContact(
  id: 'fixture-contact',
  name: 'Synthetic contact',
  agency: 'Test fixture only',
  category: DirectoryCategory.otherServices,
  municipality: 'Roxas City',
  phoneNumbers: [ContactChannel(label: 'Fixture', value: '0000-fixture')],
  sourceTitle: 'Reserved example-domain fixture',
  sourceUrl: 'https://example.com/contact',
  lastVerifiedOn: '2026-12-10',
  verification: DirectoryVerification.needsUpdating,
);

const _option = TransportOption(
  id: 'fixture-route',
  origin: 'Roxas City',
  destination: 'Fixture destination',
  mode: TransportMode.van,
  boardingPoint: 'Fixture terminal only',
  sourceTitle: 'Reserved example-domain fixture',
  sourceUrl: 'https://example.com/route',
  checkedOn: '2026-12-10',
);

const _place = ExplorePlace(
  id: 'fixture-place',
  areaId: 'roxas-city',
  name: 'Synthetic fixture eatery',
  category: ExploreCategory.dining,
  summary: 'Synthetic fixture only; not a real establishment.',
  location: 'Fixture location',
  openingHours: 'Fixture hours only',
  phoneNumbers: ['0000-fixture'],
  sourceTitle: 'Reserved example-domain fixture',
  sourceUrl: 'https://example.com/place',
  checkedOn: '2026-12-10',
);

const _shop = ExplorePlace(
  id: 'new-fixture-shop',
  areaId: 'roxas-city',
  name: 'Synthetic fixture shop',
  category: ExploreCategory.shopping,
  summary: 'Synthetic fixture only; not a real establishment.',
  sourceTitle: 'Reserved example-domain fixture',
  sourceUrl: 'https://example.com/shop',
  checkedOn: '2026-12-10',
);
