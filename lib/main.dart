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
  const sentryDsn = String.fromEnvironment('SENTRY_DSN');

  if (sentryDsn.isEmpty) {
    _runApp(designRuntime);
    return;
  }

  await SentryFlutter.init(
    (options) {
      options.dsn = sentryDsn;
      options.environment = const String.fromEnvironment(
        'SENTRY_ENVIRONMENT',
        defaultValue: 'development',
      );
      options.sendDefaultPii = false;
      options.debug = false;
      options.enableAutoSessionTracking = true;
    },
    appRunner: () => _runApp(designRuntime),
  );
}

void _runApp(DesignRuntimeController designRuntime) {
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
  // Render immediately with generated local tokens. The design server is
  // development-only and must never block the first Android frame.
  unawaited(designRuntime.refresh());
  designRuntime.startPolling();

  // Optional cloud services must never delay the first Flutter frame.
  unawaited(SupabaseService.initialize());
  unawaited(CloudSync.restoreStatus());
  unawaited(AppAnalytics.initialize());
}

const _clarityProjectId = String.fromEnvironment('CLARITY_PROJECT_ID');
