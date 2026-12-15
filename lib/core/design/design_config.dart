import 'package:flutter/material.dart';

import '../../generated/design/app_brand.dart';
import '../../generated/design/design_tokens.dart';

/// The active design configuration used by the Flutter application.
///
/// [current] starts with generated local tokens and is replaced by the live
/// design runtime when the local design server is available.
class DesignConfig {
  DesignConfig({
    required this.appName,
    required this.tagline,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.textPrimaryColor,
    required this.textSecondaryColor,
    required this.borderColor,
    required this.fontFamily,
    required this.radiusMedium,
    required this.spacingBase,
    required this.logoUrl,
    required this.splashEnabled,
    required this.showSplashTagline,
  });

  factory DesignConfig.fallback() => DesignConfig(
        appName: DesignBrand.appName,
        tagline: DesignBrand.tagline,
        primaryColor: _hex(DesignColors.primary),
        secondaryColor: _hex(DesignColors.secondary),
        backgroundColor: _hex(DesignColors.background),
        surfaceColor: _hex(DesignColors.surface),
        textPrimaryColor: _hex(DesignColors.textPrimary),
        textSecondaryColor: _hex(DesignColors.textSecondary),
        borderColor: _hex(DesignColors.border),
        fontFamily: DesignTypography.fontFamily,
        radiusMedium: DesignRadius.medium,
        spacingBase: DesignSpacing.value4,
        logoUrl: 'assets/design/logo/fitness-pro-icon.svg',
        splashEnabled: true,
        showSplashTagline: true,
      );

  static DesignConfig current = DesignConfig.fallback();

  final String appName;
  final String tagline;
  final String primaryColor;
  final String secondaryColor;
  final String backgroundColor;
  final String surfaceColor;
  final String textPrimaryColor;
  final String textSecondaryColor;
  final String borderColor;
  final String fontFamily;
  final double radiusMedium;
  final double spacingBase;
  final String logoUrl;
  final bool splashEnabled;
  final bool showSplashTagline;

  Color get primary => _color(primaryColor, DesignColors.primary);
  Color get secondary => _color(secondaryColor, DesignColors.secondary);
  Color get background => _color(backgroundColor, DesignColors.background);
  Color get surface => _color(surfaceColor, DesignColors.surface);
  Color get textPrimary => _color(textPrimaryColor, DesignColors.textPrimary);
  Color get textSecondary =>
      _color(textSecondaryColor, DesignColors.textSecondary);
  Color get border => _color(borderColor, DesignColors.border);

  static Color _color(String value, Color fallback) {
    final hex = value.replaceFirst('#', '');
    final normalized = hex.length == 6 ? 'FF$hex' : hex;
    final parsed = int.tryParse(normalized, radix: 16);
    return parsed == null ? fallback : Color(parsed);
  }

  static String _hex(Color color) =>
      '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
}
