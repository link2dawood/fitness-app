import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'design_config.dart';
import '../../generated/design/app_brand.dart';
import '../../generated/design/design_tokens.dart';

class DesignRuntimeConfig {
  const DesignRuntimeConfig({
    required this.appName,
    required this.tagline,
    required this.fontFamily,
    required this.primary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.radiusMedium,
    required this.spacingBase,
    required this.appLogoAsset,
    required this.splashEnabled,
    required this.showSplashTagline,
  });

  factory DesignRuntimeConfig.fallback() => const DesignRuntimeConfig(
        appName: DesignBrand.appName,
        tagline: DesignBrand.tagline,
        fontFamily: DesignTypography.fontFamily,
        primary: DesignColors.primary,
        secondary: DesignColors.secondary,
        background: DesignColors.background,
        surface: DesignColors.surface,
        textPrimary: DesignColors.textPrimary,
        textSecondary: DesignColors.textSecondary,
        border: DesignColors.border,
        radiusMedium: DesignRadius.medium,
        spacingBase: DesignSpacing.value4,
        appLogoAsset: 'assets/design/logo/fitness-pro-icon.svg',
        splashEnabled: true,
        showSplashTagline: true,
      );

  factory DesignRuntimeConfig.fromJson(Map<String, dynamic> json) {
    final brand = _map(json['brand']);
    final colors = _map(json['colors']);
    final brandColors = _map(colors['brand']);
    final typography = _map(json['typography']);
    final radius = _map(json['radius']);
    final spacing = _map(json['spacing']);
    final logo = _map(brand['logo']);
    final splash = _map(brand['splashBranding']);
    final logoVariant = splash['logoVariant']?.toString() ?? 'icon';
    final logoPath = logo[logoVariant]?.toString() ?? logo['icon']?.toString();
    final background = _color(
      brandColors['background'],
      DesignColors.background,
    );
    final textPrimary = _readableTextColor(
      brandColors['textPrimary'],
      background: background,
      fallback: DesignColors.textPrimary,
      minimumContrast: 4.5,
    );
    final textSecondary = _readableTextColor(
      brandColors['textSecondary'],
      background: background,
      fallback: DesignColors.textSecondary,
      minimumContrast: 3,
    );

    return DesignRuntimeConfig(
      appName: _string(brand['appName'], DesignBrand.appName),
      tagline: _string(brand['tagline'], DesignBrand.tagline),
      fontFamily: _string(typography['fontFamily'], DesignTypography.fontFamily),
      primary: _color(brandColors['primary'], DesignColors.primary),
      secondary: _color(brandColors['secondary'], DesignColors.secondary),
      background: background,
      surface: _color(brandColors['surface'], DesignColors.surface),
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      border: _color(brandColors['border'], DesignColors.border),
      radiusMedium: _number(radius['medium'], DesignRadius.medium),
      spacingBase: _number(spacing['4'], DesignSpacing.value4),
      appLogoAsset: _assetPath(logoPath),
      splashEnabled: splash['enabled'] is bool ? splash['enabled'] as bool : true,
      showSplashTagline: splash['showTagline'] is bool ? splash['showTagline'] as bool : true,
    );
  }

  final String appName;
  final String tagline;
  final String fontFamily;
  final Color primary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final double radiusMedium;
  final double spacingBase;
  final String appLogoAsset;
  final bool splashEnabled;
  final bool showSplashTagline;

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  static String _string(Object? value, String fallback) =>
      value is String && value.trim().isNotEmpty ? value : fallback;

  static double _number(Object? value, double fallback) =>
      value is num ? value.toDouble() : fallback;

  static Color _color(Object? value, Color fallback) {
    if (value is! String) return fallback;
    final hex = value.replaceFirst('#', '');
    final normalized = hex.length == 6 ? 'FF$hex' : hex;
    final parsed = int.tryParse(normalized, radix: 16);
    return parsed == null ? fallback : Color(parsed);
  }

  static Color _readableTextColor(
    Object? value, {
    required Color background,
    required Color fallback,
    required double minimumContrast,
  }) {
    final requested = _color(value, fallback);
    if (_contrastRatio(requested, background) >= minimumContrast) {
      return requested;
    }

    if (_contrastRatio(fallback, background) >= minimumContrast) {
      return fallback;
    }

    final black = Colors.black;
    final white = Colors.white;
    return _contrastRatio(black, background) >= _contrastRatio(white, background)
        ? black
        : white;
  }

  static double _contrastRatio(Color foreground, Color background) {
    final foregroundLuminance = foreground.computeLuminance();
    final backgroundLuminance = background.computeLuminance();
    final lighter = foregroundLuminance > backgroundLuminance
        ? foregroundLuminance
        : backgroundLuminance;
    final darker = foregroundLuminance > backgroundLuminance
        ? backgroundLuminance
        : foregroundLuminance;
    return (lighter + 0.05) / (darker + 0.05);
  }

  static String _assetPath(String? path) {
    if (path == null || path.isEmpty) return 'assets/design/logo/fitness-pro-icon.svg';
    if (path.startsWith('assets/')) return path;
    return 'assets/design/$path';
  }
}

class DesignRuntimeController extends ChangeNotifier {
  DesignRuntimeController({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  DesignRuntimeConfig _config = DesignRuntimeConfig.fallback();
  Timer? _pollTimer;
  bool _requestInFlight = false;
  bool _isLive = false;
  String? _lastError;

  DesignRuntimeConfig get config => _config;
  bool get isLive => _isLive;
  String? get lastError => _lastError;

  Future<void> load() => _fetch(notify: false);

  void startPolling() {
    _pollTimer ??= Timer.periodic(const Duration(seconds: 2), (_) => refresh());
  }

  Future<void> refresh() => _fetch(notify: true);

  Future<void> _fetch({required bool notify}) async {
    if (_requestInFlight) return;
    _requestInFlight = true;
    try {
      final next = DesignRuntimeConfig.fromJson(await _fetchPayload());
      _config = next;
      DesignConfig.current = DesignConfig(
        appName: next.appName,
        tagline: next.tagline,
        primaryColor: _hex(next.primary),
        secondaryColor: _hex(next.secondary),
        backgroundColor: _hex(next.background),
        surfaceColor: _hex(next.surface),
        textPrimaryColor: _hex(next.textPrimary),
        textSecondaryColor: _hex(next.textSecondary),
        borderColor: _hex(next.border),
        fontFamily: next.fontFamily,
        radiusMedium: next.radiusMedium,
        spacingBase: next.spacingBase,
        logoUrl: next.appLogoAsset,
        splashEnabled: next.splashEnabled,
        showSplashTagline: next.showSplashTagline,
      );
      _isLive = true;
      _lastError = null;
      if (notify) notifyListeners();
    } catch (error) {
      _isLive = false;
      _lastError = error.toString();
      if (notify) notifyListeners();
    } finally {
      _requestInFlight = false;
    }
  }

  String _runtimeUrl() {
    const configured = String.fromEnvironment('DESIGN_RUNTIME_URL');
    if (configured.isNotEmpty) return configured;
    if (kIsWeb) return 'http://127.0.0.1:4174/design-runtime.json';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:4174/design-runtime.json';
    }
    return 'http://127.0.0.1:4174/design-runtime.json';
  }

  Future<Map<String, dynamic>> _fetchPayload() async {
    final response = await _client
        .get(Uri.parse(_runtimeUrl()))
        .timeout(const Duration(seconds: 2));
    if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode}');
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static String _hex(Color color) =>
      '#${color.value.toRadixString(16).substring(2).toUpperCase()}';

  @override
  void dispose() {
    _pollTimer?.cancel();
    _client.close();
    super.dispose();
  }
}
