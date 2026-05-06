// lib/core/services/api_service.dart

import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import 'storage_service.dart';

class ApiService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    followRedirects: false,
    validateStatus: (status) => status! < 500,
  ));

  static bool _interceptorAdded = false;

  static Future<void> init() async {
    if (_interceptorAdded) return;
    _interceptorAdded = true;

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token    = await StorageService.getToken();
        final deviceId = await StorageService.getDeviceId();

        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        if (deviceId != null) {
          options.headers[ApiConstants.headerDeviceId] = deviceId;
        }
        handler.next(options);
      },
      onError: (error, handler) {
        handler.next(error);
      },
    ));
  }

  static Future<Response> post(String path, Map<String, dynamic> data) =>
      _dio.post(path, data: data);

  static Future<Response> get(String path, {Map<String, dynamic>? params}) =>
      _dio.get(path, queryParameters: params);

  static Future<Response> patch(String path, Map<String, dynamic> data) =>
      _dio.patch(path, data: data);
}