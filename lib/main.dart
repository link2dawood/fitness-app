import 'dart:async';

import 'package:clarity_flutter/clarity_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app.dart';
import 'core/analytics/app_analytics.dart';
import 'core/supabase/supabase_service.dart';
import 'core/supabase/cloud_sync.dart';
import 'data/repositories/onboarding_repository.dart';
import 'views/startup/startup_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SentryFlutter.init(
    (options) {
      const dsn = String.fromEnvironment('SENTRY_DSN');
      if (dsn.isNotEmpty) {
        options.dsn = dsn;
      }
      options.environment = const String.fromEnvironment(
        'SENTRY_ENVIRONMENT',
        defaultValue: 'development',
      );
      options.sendDefaultPii = false;
      options.debug = false;
      options.enableAutoSessionTracking = true;
    },
    appRunner: () {
      SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

      runApp(
        MultiProvider(
          providers: [
            Provider<OnboardingRepository>(
              create: (_) => OnboardingRepository(),
            ),
          ],
          child: const StartupGate(child: FitnessApp()),
        ),
      );

      // Optional cloud services must never delay the first Flutter frame.
      unawaited(SupabaseService.initialize());
      unawaited(CloudSync.restoreStatus());
      unawaited(AppAnalytics.initialize());
    },
  );
}
