import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUsageStore extends ChangeNotifier {
  AppUsageStore._(
    this._preferences, {
    required this._appOpens,
    required this._directionRequests,
  });

  static const _appOpensKey = 'local_usage_app_opens';
  static const _directionRequestsKey = 'local_usage_direction_requests';

  final SharedPreferences _preferences;
  int _appOpens;
  int _directionRequests;

  int get appOpens => _appOpens;
  int get directionRequests => _directionRequests;

  static Future<AppUsageStore> load() async {
    final preferences = await SharedPreferences.getInstance();
    return AppUsageStore._(
      preferences,
      appOpens: preferences.getInt(_appOpensKey) ?? 0,
      directionRequests: preferences.getInt(_directionRequestsKey) ?? 0,
    );
  }

  Future<void> recordAppOpen() async {
    _appOpens += 1;
    notifyListeners();
    await _preferences.setInt(_appOpensKey, _appOpens);
  }

  Future<void> recordDirectionRequest() async {
    _directionRequests += 1;
    notifyListeners();
    await _preferences.setInt(_directionRequestsKey, _directionRequests);
  }
}
