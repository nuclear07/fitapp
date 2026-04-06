import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Centralized Supabase configuration.
///
/// Checks if valid Supabase credentials are provided via --dart-define.
/// When credentials are missing or invalid, the app uses mock data mode.
class SupabaseConfig {
  static const String _supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://azonmvltjrxthlgxleuo.supabase.co',
  );
  static const String _supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImF6b25tdmx0anJ4dGhsZ3hsZXVvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ3NjMyNzIsImV4cCI6MjA5MDMzOTI3Mn0.yFg0MFfRl-SHp2ElqAv1r75xRd2U5nsngNouRnLjxE8',
  );

  /// Whether Supabase credentials are properly configured.
  static bool get isConfigured =>
      _supabaseUrl.isNotEmpty &&
      _supabaseAnonKey.isNotEmpty &&
      _supabaseUrl.startsWith('http');

  /// Whether to use mock data (inverse of isConfigured).
  static bool get useMockData => !isConfigured;

  /// The Supabase project URL.
  static String get url => _supabaseUrl;

  /// The Supabase anonymous key.
  static String get anonKey => _supabaseAnonKey;

  /// Logs the current configuration status (debug only).
  static void logStatus() {
    if (kDebugMode) {
      if (isConfigured) {
        debugPrint('✅ Supabase configured: $_supabaseUrl');
      } else {
        debugPrint('⚠️  Supabase not configured - using mock data mode');
        debugPrint('   To enable Supabase, run with:');
        debugPrint('   flutter run --dart-define=SUPABASE_URL=your_url --dart-define=SUPABASE_ANON_KEY=your_key');
      }
    }
  }
}

/// Provider for checking if mock data mode is active.
final useMockDataProvider = Provider<bool>((ref) => SupabaseConfig.useMockData);
