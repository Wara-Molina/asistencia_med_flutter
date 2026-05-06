// lib/features/auth/providers/auth_provider.dart

import 'dart:convert';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../models/user_model.dart';
import 'package:flutter/foundation.dart';

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final UserModel? user;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.error,
  });

  AuthState copyWith({bool? isLoading, bool? isAuthenticated, UserModel? user, String? error}) =>
    AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      error: error,
    );
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<void> checkAuth() async {
    final token = await StorageService.getToken();
    final userData = await StorageService.getString('user_data');
    if (token != null && userData != null) {
      state = AuthState(
        isAuthenticated: true,
        user: UserModel.fromJson(jsonDecode(userData)),
      );
    }
  }

Future<bool> login(String email, String password) async {
  state = state.copyWith(isLoading: true, error: null);

  try {
    String? deviceId = await StorageService.getDeviceId();
    if (deviceId == null) {
      deviceId = const Uuid().v4();
      await StorageService.saveDeviceId(deviceId);
    }

    // ✅ Info del dispositivo según plataforma
    String modelo = 'unknown';
    String fabricante = 'unknown';
    String versionAndroid = 'unknown';

    if (!kIsWeb) {
      try {
        final deviceInfo = DeviceInfoPlugin();
        final android = await deviceInfo.androidInfo;
        modelo = android.model;
        fabricante = android.manufacturer;
        versionAndroid = android.version.release;
      } catch (_) {}
    }

    final res = await ApiService.post(ApiConstants.login, {
      'email':            email,
      'password':         password,
      'device_id':        deviceId,
      'modelo':           modelo,
      'fabricante':       fabricante,
      'version_android':  versionAndroid,
      'version_app':      '1.0.0',
    });

    await StorageService.saveToken(res.data['token']);
    await StorageService.saveString('user_data', jsonEncode(res.data['user']));
    await ApiService.init();

    state = AuthState(
      isAuthenticated: true,
      user: UserModel.fromJson(res.data['user']),
    );
    return true;
  } catch (e) {
    String msg = 'Error de conexión';
    if (e.toString().contains('Credenciales')) msg = 'Credenciales inválidas';
    if (e.toString().contains('403'))          msg = 'Dispositivo no autorizado';
    state = state.copyWith(isLoading: false, error: msg);
    return false;
  }
}

  Future<void> logout() async {
    try { await ApiService.post(ApiConstants.logout, {}); } catch (_) {}
    await StorageService.clear();
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);