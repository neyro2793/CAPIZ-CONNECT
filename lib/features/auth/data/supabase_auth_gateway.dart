import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth_controller.dart';

class SupabaseAuthGateway implements AuthGateway {
  const SupabaseAuthGateway(this._auth);

  final GoTrueClient _auth;

  @override
  AccountSession? get currentAccount =>
      _accountFromSession(_auth.currentSession);

  @override
  Stream<AccountSession?> get accountChanges {
    return _auth.onAuthStateChange.map(
      (state) => _accountFromSession(state.session),
    );
  }

  @override
  Future<void> requestCode(String email) async {
    try {
      await _auth.signInWithOtp(email: email, shouldCreateUser: false);
    } on AuthException catch (error) {
      final notInvited =
          error.statusCode == '422' || error.code == 'otp_disabled';
      final errorKey = error.statusCode == '429'
          ? 'authRateLimited'
          : notInvited
          ? 'authEmailNotInvited'
          : 'authRequestFailed';
      throw AuthGatewayException(errorKey);
    } on Object {
      throw const AuthGatewayException('authServiceUnavailable');
    }
  }

  @override
  Future<AccountSession?> verifyCode(String email, String code) async {
    try {
      final response = await _auth.verifyOTP(
        email: email,
        token: code,
        type: OtpType.email,
      );
      return _accountFromSession(response.session);
    } on AuthException catch (error) {
      throw AuthGatewayException(
        error.statusCode == '429' ? 'authRateLimited' : 'authInvalidCode',
      );
    } on Object {
      throw const AuthGatewayException('authServiceUnavailable');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on AuthException {
      throw const AuthGatewayException('authSignOutFailed');
    } on Object {
      throw const AuthGatewayException('authServiceUnavailable');
    }
  }

  static AccountSession? _accountFromSession(Session? session) {
    final user = session?.user;
    if (user == null) return null;
    return AccountSession(id: user.id, email: user.email ?? '');
  }
}
