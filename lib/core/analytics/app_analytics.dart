import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../firebase_options.dart';

class AppAnalytics {
  AppAnalytics._();

  static FirebaseAnalytics? _analytics;

  static bool get isAvailable => _analytics != null;

  static const _key = 'privacy_analytics_v1';
  static Future<bool?> choice() async =>
      (await SharedPreferences.getInstance()).getBool(_key);

  static Future<void> save(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    if (!enabled && prefs.getBool(_key) == true) await _apply(false);
    if (!await prefs.setBool(_key, enabled)) {
      throw StateError('Could not save privacy choice');
    }
    if (enabled) await _apply(true);
  }

  static Future<void> restore() async {
    if (await choice() == true) await _apply(true);
  }

  static Future<void> _apply(bool enabled) async {
    if (!_isSupportedPlatform) return;
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final analytics = FirebaseAnalytics.instance;
    await analytics.setAnalyticsCollectionEnabled(enabled);
    _analytics = enabled ? analytics : null;
    if (enabled) await analytics.logAppOpen();
  }

  static Future<void> logTestEvent() async {
    await _analytics?.logEvent(
      name: 'analytics_test',
      parameters: const {'source': 'settings'},
    );
  }

  static bool get _isSupportedPlatform =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
}
