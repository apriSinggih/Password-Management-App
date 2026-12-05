import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/security/secure_storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({required this._storage});

  final SecureStorageService _storage;

  int _clipboardSeconds = AppConstants.defaultClipboardSeconds;
  ThemeMode _themeMode = ThemeMode.system;

  int get clipboardSeconds => _clipboardSeconds;
  ThemeMode get themeMode => _themeMode;

  Future<void> init() async {
    final stored = await _storage.read(AppConstants.keyClipboardSeconds);
    _clipboardSeconds =
        int.tryParse(stored ?? '') ?? AppConstants.defaultClipboardSeconds;
    final storedTheme = await _storage.read(AppConstants.keyThemeMode);
    _themeMode = _parseThemeMode(storedTheme);
    notifyListeners();
  }

  Future<void> setClipboardSeconds(int seconds) async {
    _clipboardSeconds = seconds;
    await _storage.write(
      AppConstants.keyClipboardSeconds,
      seconds.toString(),
    );
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _storage.write(AppConstants.keyThemeMode, mode.name);
    notifyListeners();
  }

  Future<void> toggleLightDark(Brightness currentBrightness) {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    return setThemeMode(next);
  }

  ThemeMode _parseThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
