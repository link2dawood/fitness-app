import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app.dart';
import 'core/analytics/app_analytics.dart';
import 'core/design/design_runtime.dart';
import 'core/supabase/supabase_service.dart';
import 'core/supabase/cloud_sync.dart';
import 'data/repositories/onboarding_repository.dart';
import 'views/startup/startup_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const sentryDsn = String.fromEnvironment('SENTRY_DSN');
  if (sentryDsn.trim().isEmpty) {
    _runApp();
    return;
  }

  await SentryFlutter.init(
    (options) {
      options.dsn = sentryDsn.trim();
      options.environment = const String.fromEnvironment(
        'SENTRY_ENVIRONMENT',
        defaultValue: 'development',
      );
      options.sendDefaultPii = false;
      options.debug = false;
      options.enableAutoSessionTracking = true;
    },
    appRunner: _runApp,
  );
}

void _runApp() {
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  final designRuntime = DesignRuntimeController();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<DesignRuntimeController>.value(
          value: designRuntime,
        ),
        Provider<OnboardingRepository>(
          create: (_) => OnboardingRepository(),
        ),
      ],
      child: const StartupGate(child: FitnessApp()),
    ),
  );

  unawaited(designRuntime.refresh());
  designRuntime.startPolling();

  // Optional cloud services must never delay the first Flutter frame.
  unawaited(SupabaseService.initialize());
  unawaited(CloudSync.restoreStatus());
  unawaited(AppAnalytics.initialize());
}
