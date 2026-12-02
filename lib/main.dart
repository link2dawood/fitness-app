import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app.dart';
import 'data/repositories/onboarding_repository.dart';
import 'views/startup/startup_gate.dart';

Future<void> main() async {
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
    },
    appRunner: () {
      WidgetsFlutterBinding.ensureInitialized();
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
    },
  );
}
