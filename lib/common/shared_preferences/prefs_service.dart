import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  PrefsService._();

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('PrefsService not initialized. Call PrefsService.init() first.');
    }
    return _prefs!;
  }
}

