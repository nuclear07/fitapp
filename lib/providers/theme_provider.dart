import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitpro/services/local/preferences_service.dart';

/// Manages dark/light mode toggle with persistence via [PreferencesService].
class ThemeNotifier extends StateNotifier<bool> {
  final PreferencesService _prefsService;

  ThemeNotifier(this._prefsService) : super(_prefsService.isDarkMode);

  /// Toggles between dark and light mode and persists the choice.
  Future<void> toggle() async {
    state = !state;
    await _prefsService.setDarkMode(state);
  }

  /// Explicitly sets dark mode on or off.
  Future<void> setDarkMode(bool value) async {
    state = value;
    await _prefsService.setDarkMode(value);
  }
}

/// Provides the current theme mode as a `bool` (`true` = dark).
final themeProvider = StateNotifierProvider<ThemeNotifier, bool>((ref) {
  final prefsService = ref.watch(preferencesServiceProvider);
  return ThemeNotifier(prefsService);
});
