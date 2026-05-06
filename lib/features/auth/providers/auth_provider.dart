// lib/features/auth/providers/auth_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/device_info_service.dart';
import '../../../core/services/storage_service.dart';

import '../models/user_model.dart';

// ─────────────────────────────────────────────
// STATE
// ─────────────────────────────────────────────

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

  AuthState copyWith({

    bool? isLoading,

    bool? isAuthenticated,

    UserModel? user,

    String? error,

  }) {

    return AuthState(

      isLoading:
          isLoading ?? this.isLoading,

      isAuthenticated:
          isAuthenticated
              ?? this.isAuthenticated,

      user:
          user ?? this.user,

      error:
          error,
    );
  }
}

// ─────────────────────────────────────────────
// NOTIFIER
// ─────────────────────────────────────────────

class AuthNotifier
    extends StateNotifier<AuthState> {

  AuthNotifier()
      : super(const AuthState());

  // ───────────────────────────────────────────
  // CHECK AUTH
  // ───────────────────────────────────────────

  Future<void> checkAuth() async {

    final token =
        await StorageService.getToken();

    final userData =
        await StorageService.getUserData();

    if (

        token != null &&
        userData != null

    ) {

      await ApiService.init();

      state = AuthState(

        isAuthenticated: true,

        user:
            UserModel.fromJson(
              userData,
            ),
      );
    }
  }

  // ───────────────────────────────────────────
  // LOGIN
  // ───────────────────────────────────────────

  Future<bool> login(

    String email,

    String password,

  ) async {

    state = state.copyWith(

      isLoading: true,

      error: null,
    );

    try {

      // Device ID
      String? deviceId =
          await StorageService
              .getDeviceId();

      if (deviceId == null) {

        final info =
            await DeviceInfoService
                .getDeviceInfo();

        deviceId =
            info.uniqueId;

        await StorageService
            .saveDeviceId(
              deviceId,
            );
      }

      // Device info
      final info =
          await DeviceInfoService
              .getDeviceInfo();

      // Login API
      final res = await ApiService.post(

        ApiConstants.login,

        {

          'email':
              email,

          'password':
              password,

          'device_id':
              deviceId,

          'modelo':
              info.modelo,

          'fabricante':
              info.fabricante,

          'version_android':
              info.androidVersion,

          'version_app':
              info.appVersion,

          'es_root':
              info.esRoot,

          'es_emulador':
              info.esEmulador,

          'bateria_porcentaje':
              info.bateria,
        },
      );

      // Guardar token
      await StorageService.saveToken(
        res.data['token'],
      );

      // Guardar usuario
      await StorageService.saveUserData(
        res.data['user'],
      );

      // Init API
      await ApiService.init();

      state = AuthState(

        isAuthenticated: true,

        user:
            UserModel.fromJson(
              res.data['user'],
            ),
      );

      return true;

    } catch (e) {

      String msg =
          'Error de conexión';

      if (
          e.toString()
              .contains('Credenciales')
      ) {

        msg =
            'Credenciales inválidas';
      }

      if (
          e.toString()
              .contains('403')
      ) {

        msg =
            'Dispositivo no autorizado';
      }

      state = state.copyWith(

        isLoading: false,

        error: msg,
      );

      return false;
    }
  }

  // ───────────────────────────────────────────
  // LOGOUT
  // ───────────────────────────────────────────

  Future<void> logout() async {

    try {

      await ApiService.post(
        ApiConstants.logout,
        {},
      );

    } catch (_) {}

    await StorageService.logout();

    state = const AuthState();
  }
}

// ─────────────────────────────────────────────
// PROVIDER
// ─────────────────────────────────────────────

final authProvider =
    StateNotifierProvider<
      AuthNotifier,
      AuthState
    >((ref) {

  return AuthNotifier();
});