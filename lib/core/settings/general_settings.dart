import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/app_language.dart';
import 'settings_record.dart';

class GeneralSettings extends ChangeNotifier {
  GeneralSettings._();
  static final instance = GeneralSettings._();
  static const channel = MethodChannel('fitness_pro/general_settings');
  bool weightImperial = false;
  bool heightImperial = false;
  bool keepScreenOn = false;
  AppLanguage language = AppLanguage.english;
  ThemeMode themeMode = ThemeMode.light;

  Future<void> load() async {
    final prefs = await SettingsRecord.load('general_');
    final weight = prefs.getBool('general_weight_imperial') ?? false;
    final height = prefs.getBool('general_height_imperial') ?? false;
    var screen = prefs.getBool('general_keep_screen_on') ?? false;
    final selectedLanguage = AppLanguage.fromCode(
      prefs.getString('general_language'),
    );
    final selectedTheme = switch (prefs.getString('general_theme_mode')) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    if (!kIsWeb) {
      try {
        await channel
            .invokeMethod<void>('keepScreenOn', screen)
            .timeout(const Duration(seconds: 2));
      } on MissingPluginException {
        // Native screen control is currently available on Android.
      } on PlatformException {
        screen = false;
      } on TimeoutException {
        // A device-specific native channel must never block app startup.
        screen = false;
      }
    }
    weightImperial = weight;
    heightImperial = height;
    keepScreenOn = screen;
    language = selectedLanguage;
    themeMode = selectedTheme;
    notifyListeners();
  }

  Future<void> resetPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in [
      'general_record_v1',
      'general_weight_imperial',
      'general_height_imperial',
      'general_keep_screen_on',
      'general_language',
      'general_theme_mode',
    ]) {
      if (!await prefs.remove(key)) {
        throw StateError('Could not reset app settings');
      }
    }
  }

  Future<void> setUnits({required bool weight, required bool height}) async {
    final prefs = await SettingsRecord.load('general_');
    await prefs.update({
      'general_weight_imperial': weight,
      'general_height_imperial': height,
    });
    weightImperial = weight;
    heightImperial = height;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage value) async {
    final prefs = await SettingsRecord.load('general_');
    if (!await prefs.setString('general_language', value.code)) {
      throw StateError('Could not save language');
    }
    language = value;
    notifyListeners();
  }

  Future<void> setKeepScreenOn(bool enabled) async {
    if (!kIsWeb) await channel.invokeMethod<void>('keepScreenOn', enabled);
    try {
      final prefs = await SettingsRecord.load('general_');
      await prefs.setBool('general_keep_screen_on', enabled);
    } catch (_) {
      await channel.invokeMethod<void>('keepScreenOn', keepScreenOn);
      rethrow;
    }
    keepScreenOn = enabled;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    final prefs = await SettingsRecord.load('general_');
    final saved = switch (value) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
    if (!await prefs.setString('general_theme_mode', saved)) {
      throw StateError('Could not save theme preference');
    }
    themeMode = value;
    notifyListeners();
  }
}
