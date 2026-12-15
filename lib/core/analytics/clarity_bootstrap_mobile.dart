import 'package:clarity_flutter/clarity_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

Widget wrapWithClarity(Widget app, String projectId) {
  final isMobile =
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  if (!isMobile || projectId.trim().isEmpty) return app;

  return ClarityWidget(
    app: app,
    clarityConfig: ClarityConfig(
      projectId: projectId,
      logLevel: LogLevel.None,
    ),
  );
}
