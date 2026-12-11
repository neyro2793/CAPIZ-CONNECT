import 'dart:async';

import 'package:material_ui/material_ui.dart';

enum AuthStatus {
  unconfigured,
  restoring,
  guest,
  busy,
  authenticated,
  unavailable,
}

class AccountSession {
  const AccountSession({required this.id, required this.email});

  final String id;
  final String email;
}

class AuthGatewayException implements Exception {
  const AuthGatewayException(this.messageKey);

  final String messageKey;
}

abstract interface class AuthGateway {
  AccountSession? get currentAccount;
  Stream<AccountSession?> get accountChanges;
  Future<void> requestCode(String email);
  Future<AccountSession?> verifyCode(String email, String code);
  Future<void> signOut();
}

class AuthController extends ChangeNotifier {
  AuthController({AuthGateway? gateway, bool unavailable = false})
    : _gateway = gateway,
      _status = unavailable
          ? AuthStatus.unavailable
          : gateway == null
          ? AuthStatus.unconfigured
          : AuthStatus.restoring {
    if (gateway == null) return;
    _subscription = gateway.accountChanges.listen(
      _handleAccountChange,
      onError: (_) => _handleServiceError(),
    );
    _account = gateway.currentAccount;
    _status = _account == null ? AuthStatus.guest : AuthStatus.authenticated;
  }

  AuthController.unconfigured() : this();
  AuthController.unavailable() : this(unavailable: true);

  final AuthGateway? _gateway;
  StreamSubscription<AccountSession?>? _subscription;
  AuthStatus _status;
  AccountSession? _account;
  String? _errorKey;
  bool _disposed = false;

  AuthStatus get status => _status;
  AccountSession? get account => _account;
  String? get errorKey => _errorKey;
  bool get isBusy => _status == AuthStatus.busy;

  void clearError() {
    if (_errorKey == null || _disposed) return;
    _errorKey = null;
    notifyListeners();
  }

  Future<bool> requestCode(String email) async {
    return _runRequest(() => _gateway!.requestCode(email.trim()));
  }

  Future<bool> verifyCode(String email, String code) async {
    final verified = await _runRequest(() async {
      final account = await _gateway!.verifyCode(email.trim(), code.trim());
      if (account == null) {
        throw const AuthGatewayException('authInvalidCode');
      }
      _account = account;
    });
    if (verified && !_disposed) {
      _status = AuthStatus.authenticated;
      notifyListeners();
    }
    return verified;
  }

  Future<bool> signOut() async {
    final gateway = _gateway;
    if (gateway == null || _status == AuthStatus.busy) return false;
    _status = AuthStatus.busy;
    _errorKey = null;
    notifyListeners();
    try {
      await gateway.signOut();
      if (_disposed) return true;
      _account = null;
      _status = AuthStatus.guest;
      notifyListeners();
      return true;
    } on AuthGatewayException catch (error) {
      _restoreStateAfterError(error.messageKey);
      return false;
    } on Object {
      _restoreStateAfterError('authServiceUnavailable');
      return false;
    }
  }

  Future<bool> _runRequest(Future<void> Function() action) async {
    if (_gateway == null || _status == AuthStatus.busy) return false;
    _status = AuthStatus.busy;
    _errorKey = null;
    notifyListeners();
    try {
      await action();
      if (_disposed) return true;
      _status = _account == null ? AuthStatus.guest : AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on AuthGatewayException catch (error) {
      _restoreStateAfterError(error.messageKey);
      return false;
    } on Object {
      _restoreStateAfterError('authServiceUnavailable');
      return false;
    }
  }

  void _restoreStateAfterError(String errorKey) {
    if (_disposed) return;
    _errorKey = errorKey;
    _status = _account == null ? AuthStatus.guest : AuthStatus.authenticated;
    notifyListeners();
  }

  void _handleAccountChange(AccountSession? account) {
    if (_disposed) return;
    _account = account;
    _status = account == null ? AuthStatus.guest : AuthStatus.authenticated;
    _errorKey = null;
    notifyListeners();
  }

  void _handleServiceError() {
    if (_disposed) return;
    _account = null;
    _status = AuthStatus.unavailable;
    _errorKey = 'authServiceUnavailable';
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
