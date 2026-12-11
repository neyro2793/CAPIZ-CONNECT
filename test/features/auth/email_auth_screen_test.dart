import 'dart:async';

import 'package:capiz_connect/features/auth/auth_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_app.dart';
import 'fake_auth_gateway.dart';

void main() {
  testWidgets('Email validation, code validation, resend, and sign-in work', (
    tester,
  ) async {
    final gateway = FakeAuthGateway();
    await pumpTestApp(
      tester,
      contacts: const [],
      authController: AuthController(gateway: gateway),
    );
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('signInButton')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('authSubmit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('authEmail')),
      'tester@example.com',
    );
    await tester.tap(find.byKey(const Key('authSubmit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('authCode')), findsOneWidget);
    await tester.tap(find.byKey(const Key('authSubmit')));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter the six-digit code from your email.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('authResend')));
    await tester.tap(find.byKey(const Key('authResend')));
    await tester.pumpAndSettle();
    expect(gateway.requestCount, 2);

    await tester.enterText(find.byKey(const Key('authCode')), '123456');
    await tester.ensureVisible(find.byKey(const Key('authSubmit')));
    await tester.tap(find.byKey(const Key('authSubmit')));
    await tester.pumpAndSettle();
    expect(find.text('tester@example.com'), findsOneWidget);
    await tester.tap(find.byKey(const Key('signOutButton')));
    await tester.pumpAndSettle();
    expect(find.text('Guest mode'), findsOneWidget);
    expect(gateway.currentAccount, isNull);
  });

  testWidgets('Busy request disables duplicate submission', (tester) async {
    final gateway = FakeAuthGateway();
    await pumpTestApp(
      tester,
      contacts: const [],
      authController: AuthController(gateway: gateway),
    );
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('signInButton')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('authEmail')),
      'tester@example.com',
    );
    gateway.requestCompleter = Completer<void>();
    await tester.tap(find.byKey(const Key('authSubmit')));
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('authSubmit')))
          .onPressed,
      isNull,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    gateway.requestCompleter!.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('authCode')), findsOneWidget);
  });

  testWidgets('Small-screen Filipino email flow remains usable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final gateway = FakeAuthGateway();
    await pumpTestApp(
      tester,
      contacts: const [],
      initialValues: const {'settings.locale': 'fil'},
      authController: AuthController(gateway: gateway),
    );
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('signInButton')));
    await tester.tap(find.byKey(const Key('signInButton')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('authEmail')),
      'tester@example.com',
    );
    await tester.ensureVisible(find.byKey(const Key('authSubmit')));
    await tester.tap(find.byKey(const Key('authSubmit')));
    await tester.pumpAndSettle();
    expect(find.text('Ilagay ang email code'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
