import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsumind_ui/tsumind_ui.dart';

/// Nối `tsumind_ui` vào kho cài đặt của app; chỉ dùng để dọn khoá cũ của gói này (`legacy_cleanup.dart`).
final class PrefsKeyValueStore implements TsuKeyValueStore {
  PrefsKeyValueStore(this._prefs);
  final SharedPreferences _prefs;

  @override
  Future<String?> read(String key) async => _prefs.getString(key);
  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);
  @override
  Future<void> delete(String key) => _prefs.remove(key);
}
