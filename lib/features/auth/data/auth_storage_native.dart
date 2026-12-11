import 'package:supabase_flutter/supabase_flutter.dart';

import 'secure_auth_storage.dart';

LocalStorage createAuthStorage() => const SecureAuthStorage();
