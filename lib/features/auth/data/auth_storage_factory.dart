import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_storage_web.dart'
    if (dart.library.io) 'auth_storage_native.dart'
    as platform;

LocalStorage createAuthStorage() => platform.createAuthStorage();
