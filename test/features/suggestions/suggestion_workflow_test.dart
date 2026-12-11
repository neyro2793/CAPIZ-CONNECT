import 'dart:convert';

import 'package:capiz_connect/features/auth/auth_controller.dart';
import 'package:capiz_connect/features/suggestions/models/content_suggestion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_app.dart';
import '../auth/fake_auth_gateway.dart';
import 'fake_suggestion_repository.dart';

void main() {
  testWidgets('Guests can save locally but cannot transmit a suggestion', (
    tester,
  ) async {
    final repository = FakeSuggestionRepository();
    final fixture = await pumpTestApp(
      tester,
      contacts: const [],
      suggestionRepository: repository,
    );
    await _openExploreSuggestion(tester);
    await tester.enterText(
      find.byKey(const Key('suggestionTargetName')),
      'Synthetic guest place',
    );
    await tester.enterText(
      find.byKey(const Key('suggestionDetails')),
      'A synthetic guest suggestion for local persistence only.',
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('submitSuggestionRemote')))
          .onPressed,
      isNull,
    );
    await tester.ensureVisible(find.byKey(const Key('saveSuggestionLocal')));
    await tester.tap(find.byKey(const Key('saveSuggestionLocal')));
    await tester.pumpAndSettle();

    expect(fixture.suggestionStore.suggestions, hasLength(1));
    expect(fixture.suggestionStore.suggestions.single.isLocal, isTrue);
    expect(repository.submitCalls, 0);
    expect(
      find.text(
        'Suggestion saved on this device. It has not been transmitted or reviewed.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Signed-in submission becomes pending only after server success',
    (tester) async {
      final repository = FakeSuggestionRepository();
      final auth = _signedInAuth();
      final fixture = await pumpTestApp(
        tester,
        contacts: const [],
        authController: auth,
        suggestionRepository: repository,
      );
      await _openExploreSuggestion(tester);
      await tester.enterText(
        find.byKey(const Key('suggestionTargetName')),
        'Synthetic reviewed place',
      );
      await tester.enterText(
        find.byKey(const Key('suggestionDetails')),
        'A synthetic remote submission fixture for testing.',
      );
      await tester.ensureVisible(
        find.byKey(const Key('submitSuggestionRemote')),
      );
      await tester.tap(find.byKey(const Key('submitSuggestionRemote')));
      await tester.pumpAndSettle();

      expect(repository.submitCalls, 1);
      expect(fixture.suggestionStore.suggestions.single.id, 'remote-1');
      expect(
        fixture.suggestionStore.suggestions.single.status,
        SuggestionStatus.pending,
      );
      expect(
        find.text('Submitted for admin review. It is not published yet.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Failed remote submission keeps an explicitly untransmitted draft',
    (tester) async {
      final repository = FakeSuggestionRepository()
        ..submitError = StateError('Synthetic network failure');
      final auth = _signedInAuth();
      final fixture = await pumpTestApp(
        tester,
        contacts: const [],
        authController: auth,
        suggestionRepository: repository,
      );
      await _openExploreSuggestion(tester);
      await tester.enterText(
        find.byKey(const Key('suggestionTargetName')),
        'Synthetic offline place',
      );
      await tester.enterText(
        find.byKey(const Key('suggestionDetails')),
        'A synthetic failed submission fixture for testing.',
      );
      await tester.ensureVisible(
        find.byKey(const Key('submitSuggestionRemote')),
      );
      await tester.tap(find.byKey(const Key('submitSuggestionRemote')));
      await tester.pumpAndSettle();

      expect(fixture.suggestionStore.suggestions.single.isLocal, isTrue);
      expect(find.byKey(const Key('suggestionDetails')), findsOneWidget);
      expect(
        find.text(
          'Submission failed; the suggestion remains saved locally and has not been transmitted.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('Signed-in non-admin cannot open the review inbox', (
    tester,
  ) async {
    final repository = FakeSuggestionRepository(
      suggestions: [_pendingSuggestion],
    );
    final auth = _signedInAuth();
    await pumpTestApp(
      tester,
      contacts: const [],
      authController: auth,
      suggestionRepository: repository,
    );
    await _openAdmin(tester);

    expect(find.text('Admin access required'), findsOneWidget);
    expect(find.byKey(const Key('publish-pending-fixture')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Admin publishes reviewed JSON and refreshes merged content', (
    tester,
  ) async {
    final repository = FakeSuggestionRepository(
      isAdmin: true,
      suggestions: [_pendingSuggestion],
    );
    final auth = _signedInAuth();
    final fixture = await pumpTestApp(
      tester,
      contacts: const [],
      authController: auth,
      suggestionRepository: repository,
    );
    await _openAdmin(tester);
    await tester.ensureVisible(
      find.byKey(const Key('publish-pending-fixture')),
    );
    await tester.tap(find.byKey(const Key('publish-pending-fixture')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('publishPayload')),
      jsonEncode(_reviewedPlacePayload),
    );
    await tester.tap(find.byKey(const Key('confirmPublish')));
    await tester.pumpAndSettle();

    expect(repository.publishCalls, 1);
    expect(repository.publishedKey, 'fixture-new-shop');
    expect(repository.suggestions.single.status, SuggestionStatus.approved);
    expect(
      fixture.contentStore.places
          .singleWhere((place) => place.id == 'fixture-new-shop')
          .name,
      'Reviewed Synthetic Shop',
    );
    expect(
      find.text('Approved and published. The content feed was refreshed.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Small-screen admin rejects invalid JSON and can reject a suggestion',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = FakeSuggestionRepository(
        isAdmin: true,
        suggestions: [_pendingSuggestion],
      );
      final auth = _signedInAuth();
      await pumpTestApp(
        tester,
        contacts: const [],
        authController: auth,
        suggestionRepository: repository,
      );
      await _openAdmin(tester);
      await tester.ensureVisible(
        find.byKey(const Key('publish-pending-fixture')),
      );
      await tester.tap(find.byKey(const Key('publish-pending-fixture')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('publishPayload')), '{}');
      await tester.tap(find.byKey(const Key('confirmPublish')));
      await tester.pumpAndSettle();
      expect(repository.publishCalls, 0);
      expect(
        find.text(
          'Enter a valid JSON object whose id exactly matches the content key.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Reject suggestion'));
      await tester.tap(find.text('Reject suggestion'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Synthetic rejection notes.',
      );
      await tester.tap(find.text('Reject suggestion').last);
      await tester.pumpAndSettle();
      expect(repository.suggestions.single.status, SuggestionStatus.rejected);
      expect(
        repository.suggestions.single.reviewNotes,
        'Synthetic rejection notes.',
      );
      expect(
        find.text('Suggestion rejected and audit recorded.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Shopping and dining filters expose Roxas business actions', (
    tester,
  ) async {
    await pumpTestApp(tester, contacts: const []);
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('explore-category-shopping')),
    );
    await tester.tap(find.byKey(const Key('explore-category-shopping')));
    await tester.pumpAndSettle();
    expect(find.text('5 places found'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('place-roxas-carol-square-superstar-bazar')),
    );
    expect(find.text('Carol Square Plaza & Superstar Bazar'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('explore-category-dining')),
    );
    await tester.tap(find.byKey(const Key('explore-category-dining')));
    await tester.pumpAndSettle();
    expect(find.text('11 places found'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('exploreSearch')), 'Ninos');
    await tester.pump();
    expect(find.text('1 place found'), findsOneWidget);
    expect(find.byKey(const Key('place-roxas-ninos-pizzeria')), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('suggest-place-roxas-ninos-pizzeria')),
    );
    await tester.tap(
      find.byKey(const Key('suggest-place-roxas-ninos-pizzeria')),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('suggestionTargetName')))
          .controller
          ?.text,
      'Ninos Pizzeria',
    );
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const Key('suggestionTargetName')),
              matching: find.byType(EditableText),
            ),
          )
          .readOnly,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });
}

AuthController _signedInAuth() {
  final gateway = FakeAuthGateway(initialAccount: FakeAuthGateway.session);
  final controller = AuthController(gateway: gateway);
  addTearDown(gateway.dispose);
  return controller;
}

Future<void> _openExploreSuggestion(WidgetTester tester) async {
  await tester.tap(find.text('Explore'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('suggestExploreAddition')));
  await tester.tap(find.byKey(const Key('suggestExploreAddition')));
  await tester.pumpAndSettle();
}

Future<void> _openAdmin(WidgetTester tester) async {
  await tester.tap(find.text('Profile'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('adminReviewButton')));
  await tester.tap(find.byKey(const Key('adminReviewButton')));
  await tester.pumpAndSettle();
}

final _pendingSuggestion = ContentSuggestion(
  id: 'pending-fixture',
  module: SuggestionModule.explore,
  action: SuggestionAction.add,
  targetName: 'Fixture New Shop',
  details: 'Synthetic pending suggestion for widget tests only.',
  sourceUrl: 'https://example.com/evidence',
  createdAt: DateTime.utc(2026, 12, 10, 8),
  status: SuggestionStatus.pending,
);

const _reviewedPlacePayload = {
  'id': 'fixture-new-shop',
  'areaId': 'roxas-city',
  'name': 'Reviewed Synthetic Shop',
  'category': 'shopping',
  'summary': 'Synthetic reviewed record; not a real business.',
  'location': 'Fixture location only',
  'sourceTitle': 'Reserved example-domain fixture',
  'sourceUrl': 'https://example.com/evidence',
  'checkedOn': '2026-12-10',
};
