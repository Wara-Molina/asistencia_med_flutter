// lib/core/services/api_service.dart

import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import 'device_info_service.dart';
import 'storage_service.dart';

class ApiService {

  static final Dio dio = Dio(

    BaseOptions(

      baseUrl: ApiConstants.baseUrl,

      connectTimeout: Duration(
        seconds: ApiConstants.connectTimeoutSeconds,
      ),

      receiveTimeout: Duration(
        seconds: ApiConstants.receiveTimeoutSeconds,
      ),

      headers: {

        'Accept': 'application/json',

        'Content-Type': 'application/json',
      },

      followRedirects: false,

      validateStatus: (status) {

        return status != null && status < 500;
      },
    ),
  );

  static bool _initialized = false;

  // ─────────────────────────────────────────────
  // INIT
  // ─────────────────────────────────────────────

  static Future<void> init() async {

    if (_initialized) return;

    _initialized = true;

    ApiService.dio.interceptors.add(

      InterceptorsWrapper(

        // ─────────────────────────────────────
        // REQUEST
        // ─────────────────────────────────────

        onRequest: (
          options,
          handler,
        ) async {

          try {

            // Token
            final token =
                await StorageService.getToken();

            if (token != null) {

              options.headers['Authorization'] =
                  'Bearer $token';
            }

            // Device ID
            final deviceId =
                await StorageService.getDeviceId();

            if (deviceId != null) {

              options.headers[
                ApiConstants.headerDeviceId
              ] = deviceId;
            }

            // Device Info
            final info =
                await DeviceInfoService.getDeviceInfo();

            options.headers[
              ApiConstants.headerDeviceModelo
            ] = info.modelo;

            options.headers[
              ApiConstants.headerDeviceAndroid
            ] = info.androidVersion;

            options.headers[
              ApiConstants.headerDeviceBrand
            ] = info.fabricante;

            options.headers[
              ApiConstants.headerDeviceApp
            ] = info.appVersion;

            // Seguridad
            options.headers[
              ApiConstants.headerRoot
            ] = info.esRoot ? '1' : '0';

            options.headers[
              ApiConstants.headerEmulator
            ] = info.esEmulador ? '1' : '0';

            // Batería
            options.headers[
              ApiConstants.headerBattery
            ] = info.bateria.toString();

          } catch (_) {}

          handler.next(options);
        },

        // ─────────────────────────────────────
        // RESPONSE
        // ─────────────────────────────────────

        onResponse: (
          response,
          handler,
        ) {

          handler.next(response);
        },

        // ─────────────────────────────────────
        // ERROR
        // ─────────────────────────────────────

        onError: (
          error,
          handler,
        ) async {

          // Token inválido
          if (
              error.response?.statusCode == 401
          ) {

            await StorageService.clear();
          }

          handler.next(error);
        },
      ),
    );
  }

  // ─────────────────────────────────────────────
  // GET
  // ─────────────────────────────────────────────

  static Future<Response> get(
    String path, {
    Map<String, dynamic>? params,
  }) async {

    return ApiService.dio.get(
      path,
      queryParameters: params,
    );
  }

  // ─────────────────────────────────────────────
  // POST
  // ─────────────────────────────────────────────

  static Future<Response> post(
    String path,
    Map<String, dynamic> data,
  ) async {

    return ApiService.dio.post(
      path,
      data: data,
    );
  }

  // ─────────────────────────────────────────────
  // PATCH
  // ─────────────────────────────────────────────

  static Future<Response> patch(
    String path,
    Map<String, dynamic> data,
  ) async {

    return ApiService.dio.patch(
      path,
      data: data,
    );
  }

  // ─────────────────────────────────────────────
  // PUT
  // ─────────────────────────────────────────────

  static Future<Response> put(
    String path,
    Map<String, dynamic> data,
  ) async {

    return ApiService.dio.put(
      path,
      data: data,
    );
  }

  // ─────────────────────────────────────────────
  // DELETE
  // ─────────────────────────────────────────────

  static Future<Response> delete(
    String path, {
    Map<String, dynamic>? data,
  }) async {

    return ApiService.dio.delete(
      path,
      data: data,
    );
  }
}