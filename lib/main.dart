import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app.dart';
import 'core/analytics/app_analytics.dart';
import 'core/analytics/clarity_bootstrap.dart';
import 'core/design/design_runtime.dart';
import 'core/supabase/supabase_service.dart';
import 'core/supabase/cloud_sync.dart';
import 'data/repositories/onboarding_repository.dart';
import 'views/startup/startup_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final designRuntime = DesignRuntimeController();
  await designRuntime.load();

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

      final app = MultiProvider(
        providers: [
          ChangeNotifierProvider<DesignRuntimeController>.value(
            value: designRuntime,
          ),
          Provider<OnboardingRepository>(
            create: (_) => OnboardingRepository(),
          ),
        ],
        child: const StartupGate(child: FitnessApp()),
      );

      runApp(wrapWithClarity(app, _clarityProjectId));
      designRuntime.startPolling();

      // Optional cloud services must never delay the first Flutter frame.
      unawaited(SupabaseService.initialize());
      unawaited(CloudSync.restoreStatus());
      unawaited(AppAnalytics.initialize());
    },
  );
}

const _clarityProjectId = String.fromEnvironment('CLARITY_PROJECT_ID');
