// lib/core/services/storage_service.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _storage = FlutterSecureStorage();
  static const _keyToken    = 'auth_token';
  static const _keyDeviceId = 'device_id';
  static const _keyUser     = 'user_data';

  // Token seguro
  static Future<void> saveToken(String token) =>
      _storage.write(key: _keyToken, value: token);

  static Future<String?> getToken() =>
      _storage.read(key: _keyToken);


  static Future<void> deleteToken() =>
      _storage.delete(key: _keyToken);

  // Device ID persistente
  static Future<void> saveDeviceId(String id) =>
      _storage.write(key: _keyDeviceId, value: id);

  static Future<String?> getDeviceId() =>
      _storage.read(key: _keyDeviceId);

  // Prefs generales
  static Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  static Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  static Future<void> clear() async {
    await _storage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}