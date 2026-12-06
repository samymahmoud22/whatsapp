import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager extends ChangeNotifier {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserPhone = 'user_phone';
  static const String _keyUserName = 'user_name';
  static const String _keyUserBio = 'user_bio';
  static const String _keyUserAvatar = 'user_avatar';
  static const String _keyFingerprintEnabled = 'fingerprint_enabled';

  final SharedPreferences _prefs;

  SessionManager(this._prefs);

  bool get isLoggedIn => _prefs.getBool(_keyIsLoggedIn) ?? false;
  String get userPhone => _prefs.getString(_keyUserPhone) ?? '';
  String get userName => _prefs.getString(_keyUserName) ?? 'User';
  String get userBio => _prefs.getString(_keyUserBio) ?? 'Hey there! I am using WhatsApp.';
  String get userAvatar => _prefs.getString(_keyUserAvatar) ?? '';
  bool get isFingerprintEnabled => _prefs.getBool(_keyFingerprintEnabled) ?? false;

  Future<void> saveSession({
    required String phone,
    String? name,
    String? bio,
    String? avatar,
  }) async {
    await _prefs.setBool(_keyIsLoggedIn, true);
    await _prefs.setString(_keyUserPhone, phone);
    if (name != null) await _prefs.setString(_keyUserName, name);
    if (bio != null) await _prefs.setString(_keyUserBio, bio);
    if (avatar != null) await _prefs.setString(_keyUserAvatar, avatar);
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? bio,
    String? avatar,
  }) async {
    if (name != null) await _prefs.setString(_keyUserName, name);
    if (bio != null) await _prefs.setString(_keyUserBio, bio);
    if (avatar != null) await _prefs.setString(_keyUserAvatar, avatar);
    notifyListeners();
  }

  Future<void> setFingerprintEnabled(bool enabled) async {
    await _prefs.setBool(_keyFingerprintEnabled, enabled);
    notifyListeners();
  }

  bool getBoolSetting(String key, {bool defaultValue = true}) =>
      _prefs.getBool('setting_$key') ?? defaultValue;

  Future<void> setBoolSetting(String key, bool value) async {
    await _prefs.setBool('setting_$key', value);
    notifyListeners();
  }

  String getStringSetting(String key, {String defaultValue = ''}) =>
      _prefs.getString('setting_$key') ?? defaultValue;

  Future<void> setStringSetting(String key, String value) async {
    await _prefs.setString('setting_$key', value);
    notifyListeners();
  }

  Future<void> clearSession() async {
    await _prefs.remove(_keyIsLoggedIn);
    await _prefs.remove(_keyUserPhone);
    await _prefs.remove(_keyUserName);
    await _prefs.remove(_keyUserBio);
    await _prefs.remove(_keyUserAvatar);
    await _prefs.remove(_keyFingerprintEnabled);
    notifyListeners();
  }
}

