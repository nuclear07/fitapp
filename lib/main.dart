import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'services/local/hive_service.dart';
import 'services/local/preferences_service.dart';
import 'services/supabase/supabase_config.dart';

/// Entry point of the FitPro application.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Global error handling ───────────────────────────────────────────────
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled error: $error\n$stack');
    return true;
  };

  // ── Initialize Hive (once) ──────────────────────────────────────────────
  await Hive.initFlutter();

  // ── Initialize services before runApp ───────────────────────────────────
  final hiveService = HiveService();
  await hiveService.init(skipHiveInit: true); // Hive already initialised above

  final prefsService = PreferencesService();
  await prefsService.init();

  // ── Initialize Supabase (only when credentials are available) ───────────
  SupabaseConfig.logStatus();
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  } else {
    debugPrint('⚠️  Running in MOCK DATA mode — Supabase not initialized.');
  }

  runApp(
    ProviderScope(
      overrides: [
        preferencesServiceProvider.overrideWithValue(prefsService),
        hiveServiceProvider.overrideWithValue(hiveService),
      ],
      child: const FitProApp(),
    ),
  );
}
