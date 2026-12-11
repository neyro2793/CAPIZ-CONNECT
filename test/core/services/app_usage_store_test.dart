import 'package:capiz_connect/core/services/app_usage_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('local usage counters persist without remote analytics', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await AppUsageStore.load();
    addTearDown(store.dispose);

    expect(store.appOpens, 0);
    expect(store.directionRequests, 0);

    await store.recordAppOpen();
    await store.recordAppOpen();
    await store.recordDirectionRequest();

    final reloaded = await AppUsageStore.load();
    addTearDown(reloaded.dispose);
    expect(reloaded.appOpens, 2);
    expect(reloaded.directionRequests, 1);
  });
}
