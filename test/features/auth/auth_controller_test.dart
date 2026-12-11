import 'package:capiz_connect/features/auth/auth_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_auth_gateway.dart';

void main() {
  test('Unconfigured controller preserves guest-safe behavior', () async {
    final controller = AuthController.unconfigured();
    expect(controller.status, AuthStatus.unconfigured);
    expect(await controller.requestCode('tester@example.com'), isFalse);
    expect(await controller.signOut(), isFalse);
    controller.dispose();
  });

  test('Request and verify code establish an authenticated session', () async {
    final gateway = FakeAuthGateway();
    final controller = AuthController(gateway: gateway);
    addTearDown(() async {
      controller.dispose();
      await gateway.dispose();
    });
    expect(controller.status, AuthStatus.guest);

    expect(await controller.requestCode('  tester@example.com '), isTrue);
    expect(gateway.requestedEmail, 'tester@example.com');
    expect(controller.status, AuthStatus.guest);
    expect(await controller.verifyCode('tester@example.com', '123456'), isTrue);
    expect(controller.account, FakeAuthGateway.session);
    expect(controller.status, AuthStatus.authenticated);
  });

  test('Provider failures expose safe message keys', () async {
    final gateway = FakeAuthGateway()
      ..requestError = const AuthGatewayException('authRequestFailed');
    final controller = AuthController(gateway: gateway);
    addTearDown(() async {
      controller.dispose();
      await gateway.dispose();
    });

    expect(await controller.requestCode('tester@example.com'), isFalse);
    expect(controller.errorKey, 'authRequestFailed');
    gateway.requestError = null;
    gateway.verifyError = const AuthGatewayException('authInvalidCode');
    expect(
      await controller.verifyCode('tester@example.com', '000000'),
      isFalse,
    );
    expect(controller.errorKey, 'authInvalidCode');
    gateway.verifyError = StateError('Sensitive provider detail');
    expect(
      await controller.verifyCode('tester@example.com', '000000'),
      isFalse,
    );
    expect(controller.errorKey, 'authServiceUnavailable');
    expect(controller.account, isNull);
  });

  test('Initial and streamed sessions update account state', () async {
    final gateway = FakeAuthGateway(initialAccount: FakeAuthGateway.session);
    final controller = AuthController(gateway: gateway);
    addTearDown(() async {
      controller.dispose();
      await gateway.dispose();
    });
    expect(controller.status, AuthStatus.authenticated);
    gateway.emit(null);
    await Future<void>.delayed(Duration.zero);
    expect(controller.status, AuthStatus.guest);
    gateway.emitError();
    await Future<void>.delayed(Duration.zero);
    expect(controller.status, AuthStatus.unavailable);
    expect(controller.account, isNull);
  });

  test(
    'Local sign-out retains no account and failed sign-out is explicit',
    () async {
      final gateway = FakeAuthGateway(initialAccount: FakeAuthGateway.session);
      final controller = AuthController(gateway: gateway);
      addTearDown(() async {
        controller.dispose();
        await gateway.dispose();
      });
      gateway.signOutError = const AuthGatewayException('authSignOutFailed');
      expect(await controller.signOut(), isFalse);
      expect(controller.errorKey, 'authSignOutFailed');
      gateway.signOutError = null;
      expect(await controller.signOut(), isTrue);
      expect(controller.account, isNull);
      expect(controller.status, AuthStatus.guest);
    },
  );

  test('Disposal cancels the account subscription safely', () async {
    final gateway = FakeAuthGateway();
    final controller = AuthController(gateway: gateway);
    await Future<void>.delayed(Duration.zero);
    expect(gateway.hasListeners, isTrue);
    controller.dispose();
    await Future<void>.delayed(Duration.zero);
    expect(gateway.hasListeners, isFalse);
    await gateway.dispose();
  });
}
