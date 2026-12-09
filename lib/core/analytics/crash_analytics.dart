import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Centralizes crash and non-fatal error reporting.
///
/// Sentry is configured in [main] so it can wrap the app before the first
/// frame. This class is for reporting handled errors from feature code and
/// for checking whether a DSN was supplied to the current build.
class CrashAnalytics {
  CrashAnalytics._();

  static bool get isConfigured =>
      const String.fromEnvironment('SENTRY_DSN').trim().isNotEmpty;

  static Future<void> captureException(
    Object error,
    StackTrace stackTrace, {
    String? context,
  }) async {
    if (!isConfigured) return;

    await Sentry.captureException(
      error,
      stackTrace: stackTrace,
      withScope: (scope) {
        if (context != null && context.trim().isNotEmpty) {
          scope.setTag('error_context', context.trim());
        }
        scope.setTag('build_mode', kReleaseMode ? 'release' : 'debug');
      },
    );
  }
}
