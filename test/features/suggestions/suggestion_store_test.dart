import 'dart:convert';

import 'package:capiz_connect/features/suggestions/data/suggestion_store.dart';
import 'package:capiz_connect/features/suggestions/models/content_suggestion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final suggestion = ContentSuggestion(
    id: 'local-fixture',
    module: SuggestionModule.explore,
    action: SuggestionAction.update,
    targetId: 'fixture-place',
    targetName: 'Fixture place',
    details: 'Synthetic details for testing only.',
    sourceUrl: 'https://example.com/evidence',
    createdAt: DateTime.utc(2026, 12, 10, 8),
  );

  test('Suggestion JSON round-trips and rejects malformed records', () {
    final decoded = ContentSuggestion.tryParse(suggestion.toJson());
    expect(decoded?.id, suggestion.id);
    expect(decoded?.module, SuggestionModule.explore);
    expect(decoded?.action, SuggestionAction.update);
    expect(decoded?.targetId, 'fixture-place');
    expect(decoded?.createdAt, suggestion.createdAt);

    final remote = ContentSuggestion.fromRemote({
      'id': 'remote-fixture',
      'module': 'directory',
      'action': 'add',
      'target_name': 'Fixture office',
      'details': 'Synthetic directory details for testing.',
      'created_at': '2026-12-10T08:00:00.000Z',
    });
    expect(remote?.status, SuggestionStatus.pending);
    expect(remote?.targetName, 'Fixture office');
    expect(
      ContentSuggestion.tryParse({...suggestion.toJson(), 'status': 'unknown'}),
      isNull,
    );
    expect(ContentSuggestion.tryParse(const {}), isNull);
  });

  test(
    'Malformed persisted entries are ignored without blocking valid ones',
    () async {
      SharedPreferences.setMockInitialValues({
        'content.suggestions.v1': [
          '{bad json',
          jsonEncode(const {'id': 'incomplete'}),
          jsonEncode(suggestion.toJson()),
        ],
        'content.suggestions.legacyImported': true,
      });
      final store = await SuggestionStore.load();
      expect(store.suggestions, hasLength(1));
      expect(store.suggestions.single.id, 'local-fixture');
    },
  );

  test(
    'Legacy corrections migrate once and retain the original preference',
    () async {
      SharedPreferences.setMockInitialValues({
        'directory.corrections': [
          jsonEncode({
            'id': 'old-1',
            'contactId': 'contact-1',
            'contactName': 'Fixture office',
            'details': 'Synthetic migrated correction.',
            'createdAt': '2026-12-09T08:00:00.000Z',
          }),
          '{bad json',
        ],
      });
      final first = await SuggestionStore.load();
      expect(first.suggestions, hasLength(1));
      expect(first.suggestions.single.id, 'local-legacy-old-1');
      expect(first.suggestions.single.module, SuggestionModule.directory);
      expect(first.suggestions.single.action, SuggestionAction.update);

      final second = await SuggestionStore.load();
      expect(second.suggestions, hasLength(1));
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getStringList('directory.corrections'), hasLength(2));
    },
  );

  test('Submission status and remote refresh preserve local drafts', () async {
    SharedPreferences.setMockInitialValues({
      'content.suggestions.legacyImported': true,
    });
    final store = await SuggestionStore.load();
    final local = await store.add(
      module: SuggestionModule.transport,
      action: SuggestionAction.update,
      targetId: 'fixture-route',
      targetName: '  Fixture route  ',
      details: '  Synthetic route correction.  ',
      sourceUrl: '   ',
    );
    expect(local.targetName, 'Fixture route');
    expect(local.details, 'Synthetic route correction.');
    expect(local.sourceUrl, isNull);

    await store.markSubmitted(local.id, 'remote-1');
    expect(store.suggestions.single.id, 'remote-1');
    expect(store.suggestions.single.status, SuggestionStatus.pending);
    await store.deleteLocal('remote-1');
    expect(
      store.suggestions,
      hasLength(1),
      reason: 'Remote rows are not deletable locally.',
    );

    final draft = await store.add(
      module: SuggestionModule.general,
      action: SuggestionAction.add,
      targetName: 'Fixture idea',
      details: 'A synthetic local draft.',
    );
    await store.replaceRemote([
      local.copyWith(id: 'remote-1', status: SuggestionStatus.rejected),
    ]);
    expect(store.suggestions, hasLength(2));
    expect(store.suggestions.map((item) => item.id), contains(draft.id));
    expect(
      store.suggestions.singleWhere((item) => item.id == 'remote-1').status,
      SuggestionStatus.rejected,
    );

    final restored = await SuggestionStore.load();
    expect(restored.suggestions, hasLength(2));
    await store.deleteLocal(draft.id);
    expect(store.suggestions.map((item) => item.id), ['remote-1']);
  });
}
