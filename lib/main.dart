// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/services/background_service.dart';
import 'core/services/api_service.dart';
import 'core/services/offline_db_service.dart';

import 'app.dart';

Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();

  // Solo vertical
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Init API
  await ApiService.init();

  // Init SQLite
  await OfflineDbService.db;
await BackgroundService.initialize();
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}