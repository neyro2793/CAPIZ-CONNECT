import 'dart:async';

import 'package:capiz_connect/features/auth/auth_controller.dart';

class FakeAuthGateway implements AuthGateway {
  FakeAuthGateway({AccountSession? initialAccount})
    : currentAccount = initialAccount;

  static const session = AccountSession(
    id: 'synthetic-test-user',
    email: 'tester@example.com',
  );

  final _changes = StreamController<AccountSession?>.broadcast();
  @override
  AccountSession? currentAccount;
  Object? requestError;
  Object? verifyError;
  Object? signOutError;
  Completer<void>? requestCompleter;
  String? requestedEmail;
  int requestCount = 0;
  bool cancelled = false;
  bool get hasListeners => _changes.hasListener;

  @override
  Stream<AccountSession?> get accountChanges => _changes.stream;

  @override
  Future<void> requestCode(String email) async {
    requestCount++;
    requestedEmail = email;
    if (requestCompleter != null) await requestCompleter!.future;
    final error = requestError;
    if (error != null) throw error;
  }

  @override
  Future<AccountSession?> verifyCode(String email, String code) async {
    final error = verifyError;
    if (error != null) throw error;
    currentAccount = session;
    _changes.add(session);
    return session;
  }

  @override
  Future<void> signOut() async {
    final error = signOutError;
    if (error != null) throw error;
    currentAccount = null;
    _changes.add(null);
  }

  void emit(AccountSession? account) => _changes.add(account);
  void emitError() => _changes.addError(StateError('Synthetic stream error'));

  Future<void> dispose() async {
    cancelled = true;
    await _changes.close();
  }
}
