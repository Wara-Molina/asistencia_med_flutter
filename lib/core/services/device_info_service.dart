// lib/core/services/device_info_service.dart

import 'dart:io';

import 'package:android_id/android_id.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:root_jailbreak_sniffer/rjsniffer.dart';

class DeviceInfoModel {

  final String uniqueId;

  final String modelo;

  final String fabricante;

  final String androidVersion;

  final String appVersion;

  final bool esRoot;

  final bool esEmulador;

  final int bateria;

  DeviceInfoModel({

    required this.uniqueId,

    required this.modelo,

    required this.fabricante,

    required this.androidVersion,

    required this.appVersion,

    required this.esRoot,

    required this.esEmulador,

    required this.bateria,
  });
}

class DeviceInfoService {

  static final DeviceInfoPlugin
      _deviceInfo =
          DeviceInfoPlugin();

  static final Battery
      _battery =
          Battery();

  static const AndroidId
      _androidId =
          AndroidId();

  // ───────────────────────────────────────────
  // GET INFO
  // ───────────────────────────────────────────

  static Future<DeviceInfoModel>
      getDeviceInfo() async {

    String uniqueId = 'unknown';

    String modelo = 'unknown';

    String fabricante = 'unknown';

    String androidVersion = 'unknown';

    bool esEmulador = false;

    bool esRoot = false;

    int bateria = 0;

    String appVersion = '1.0.0';

    // ───────────────────────────────────────
    // ANDROID
    // ───────────────────────────────────────

    if (Platform.isAndroid) {

      final info =
          await _deviceInfo
              .androidInfo;

      uniqueId =
          await _androidId.getId()
              ?? info.id;

      modelo =
          info.model;

      fabricante =
          info.manufacturer;

      androidVersion =
          info.version.release;

      esEmulador =
          !info.isPhysicalDevice;

      try {

final compromised =
    await Rjsniffer
        .amICompromised;

esRoot =
    compromised == true;

      } catch (_) {

        esRoot = false;
      }
    }

    // ───────────────────────────────────────
    // BATERÍA
    // ───────────────────────────────────────

    try {

      bateria =
          await _battery
              .batteryLevel;

    } catch (_) {}

    // ───────────────────────────────────────
    // APP VERSION
    // ───────────────────────────────────────

    try {

      final packageInfo =
          await PackageInfo
              .fromPlatform();

      appVersion =
          packageInfo.version;

    } catch (_) {}

    return DeviceInfoModel(

      uniqueId: uniqueId,

      modelo: modelo,

      fabricante: fabricante,

      androidVersion: androidVersion,

      appVersion: appVersion,

      esRoot: esRoot,

      esEmulador: esEmulador,

      bateria: bateria,
    );
  }
}