import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/design/design_config.dart';
import 'core/design/design_runtime.dart';
import 'core/routes/app_routes.dart';
import 'core/settings/general_settings.dart';
import 'core/theme/app_theme.dart';

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: GeneralSettings.instance,
      builder: (context, _) {
        context.watch<DesignRuntimeController>();
        return MaterialApp(
          title: DesignConfig.current.appName.isEmpty
              ? AppStrings.appName
              : DesignConfig.current.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(DesignConfig.current),
          darkTheme: AppTheme.dark(DesignConfig.current),
          themeMode: GeneralSettings.instance.themeMode,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    );
  }
}
