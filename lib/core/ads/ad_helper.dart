import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdHelper {
  AdHelper._();

  static bool get isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<InitializationStatus>? _initialization;

  static Future<InitializationStatus> initialize() =>
      _initialization ??= MobileAds.instance.initialize();

  static String get bannerAdUnitId =>
      bannerFor(defaultTargetPlatform, release: kReleaseMode);

  @visibleForTesting
  static String bannerFor(TargetPlatform platform, {required bool release}) {
    switch (platform) {
      case TargetPlatform.android:
        return release
            ? 'ca-app-pub-5553975522423673/3255166250'
            : 'ca-app-pub-3940256099942544/6300978111';
      case TargetPlatform.iOS:
        return release
            ? 'ca-app-pub-5553975522423673/2274230840'
            : 'ca-app-pub-3940256099942544/2934735716';
      default:
        throw UnsupportedError('AdMob is only supported on Android and iOS.');
    }
  }
}
