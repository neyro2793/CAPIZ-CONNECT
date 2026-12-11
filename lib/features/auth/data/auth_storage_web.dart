import 'package:supabase_flutter/supabase_flutter.dart';

LocalStorage createAuthStorage() {
  return SharedPreferencesLocalStorage(persistSessionKey: 'capiz-connect-auth');
}
