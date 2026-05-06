// lib/core/services/storage_service.dart

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';

class StorageService {

  // ─────────────────────────────────────────────
  // SECURE STORAGE
  // ─────────────────────────────────────────────

  static const FlutterSecureStorage _secureStorage =
      FlutterSecureStorage();

  // ─────────────────────────────────────────────
  // TOKEN
  // ─────────────────────────────────────────────

  static Future<void> saveToken(
    String token,
  ) async {

    await _secureStorage.write(
      key: ApiConstants.storageToken,
      value: token,
    );
  }

  static Future<String?> getToken() async {

    return _secureStorage.read(
      key: ApiConstants.storageToken,
    );
  }

  static Future<void> deleteToken() async {

    await _secureStorage.delete(
      key: ApiConstants.storageToken,
    );
  }

  // ─────────────────────────────────────────────
  // DEVICE ID
  // ─────────────────────────────────────────────

  static Future<void> saveDeviceId(
    String deviceId,
  ) async {

    await _secureStorage.write(
      key: ApiConstants.storageDeviceId,
      value: deviceId,
    );
  }

  static Future<String?> getDeviceId() async {

    return _secureStorage.read(
      key: ApiConstants.storageDeviceId,
    );
  }

  static Future<void> deleteDeviceId() async {

    await _secureStorage.delete(
      key: ApiConstants.storageDeviceId,
    );
  }

  // ─────────────────────────────────────────────
  // USER DATA
  // ─────────────────────────────────────────────

  static Future<void> saveUserData(
    Map<String, dynamic> user,
  ) async {

    await _secureStorage.write(

      key: ApiConstants.storageUser,

      value: jsonEncode(user),
    );
  }

  static Future<Map<String, dynamic>?>
      getUserData() async {

    final json = await _secureStorage.read(
      key: ApiConstants.storageUser,
    );

    if (json == null) return null;

    return Map<String, dynamic>.from(
      jsonDecode(json),
    );
  }

  static Future<void> deleteUserData() async {

    await _secureStorage.delete(
      key: ApiConstants.storageUser,
    );
  }

  // ─────────────────────────────────────────────
  // SESIÓN ACTIVA
  // ─────────────────────────────────────────────

  static Future<void> saveSesionActiva(
    int sesionId,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setInt(
      ApiConstants.storageSesionActiva,
      sesionId,
    );
  }

  static Future<int?> getSesionActiva() async {

    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getInt(
      ApiConstants.storageSesionActiva,
    );
  }

  static Future<void> deleteSesionActiva() async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(
      ApiConstants.storageSesionActiva,
    );
  }

  // ─────────────────────────────────────────────
  // STRING
  // ─────────────────────────────────────────────

  static Future<void> saveString(
    String key,
    String value,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(key, value);
  }

  static Future<String?> getString(
    String key,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getString(key);
  }

  // ─────────────────────────────────────────────
  // BOOL
  // ─────────────────────────────────────────────

  static Future<void> saveBool(
    String key,
    bool value,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setBool(key, value);
  }

  static Future<bool?> getBool(
    String key,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getBool(key);
  }

  // ─────────────────────────────────────────────
  // INT
  // ─────────────────────────────────────────────

  static Future<void> saveInt(
    String key,
    int value,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setInt(key, value);
  }

  static Future<int?> getInt(
    String key,
  ) async {

    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getInt(key);
  }

  // ─────────────────────────────────────────────
  // LIMPIAR TODO
  // ─────────────────────────────────────────────

  static Future<void> clear() async {

    await _secureStorage.deleteAll();

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.clear();
  }

  // ─────────────────────────────────────────────
  // LOGOUT
  // ─────────────────────────────────────────────

  static Future<void> logout() async {

    await deleteToken();

    await deleteSesionActiva();

    await deleteUserData();
  }
}