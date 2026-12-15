import 'package:flutter/material.dart';

import '../../generated/design/design_tokens.dart';

class AppColors {
  AppColors._();

  // These aliases preserve the app's existing API while making the design
  // repository's generated tokens the single source of truth.
  static const Color background = DesignColors.background;
  static const Color surface = DesignColors.surface;
  static const Color surfaceLight = DesignColors.primarySoft;
  static const Color surfaceElevated = DesignColors.surfaceElevated;
  static const Color border = DesignColors.border;
  static const Color primary = DesignColors.primary;
  static const Color primaryStrong = DesignColors.primaryStrong;
  static const Color primarySoft = DesignColors.primarySoft;
  static const Color secondary = DesignColors.secondary;
  static const Color accent = DesignColors.accent;
  static const Color success = DesignColors.success;
  static const Color warning = DesignColors.warning;
  static const Color error = DesignColors.error;
  static const Color onPrimary = DesignColors.onPrimary;
  static const Color textPrimary = DesignColors.textPrimary;
  static const Color textSecondary = DesignColors.textSecondary;
  static const Color textDisabled = DesignColors.textDisabled;
}
