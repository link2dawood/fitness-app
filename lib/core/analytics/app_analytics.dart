import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

class AppAnalytics {
  AppAnalytics._();

  static FirebaseAnalytics? _analytics;

  static bool get isAvailable => _analytics != null;

  static Future<void> initialize() async {
    if (_analytics != null || !_isSupportedPlatform) return;

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _analytics = FirebaseAnalytics.instance;
      await _analytics!.logAppOpen();
    } catch (_) {
      // Analytics must never prevent the app from starting.
      _analytics = null;
    }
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
