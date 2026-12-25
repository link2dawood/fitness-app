import 'dart:io';

import 'package:fitness_pro/core/ads/ad_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (platform, file, app, banner, demo) in [
    (
      TargetPlatform.android,
      'android/app/src/main/AndroidManifest.xml',
      '5912605839',
      '3255166250',
      '6300978111',
    ),
    (
      TargetPlatform.iOS,
      'ios/Runner/Info.plist',
      '8693812303',
      '2274230840',
      '2934735716',
    ),
  ]) {
    test(
      '$platform uses its registered app and banner only serves live in release',
      () {
        const publisher = 'ca-app-pub-5553975522423673';
        expect(File(file).readAsStringSync(), contains('$publisher~$app'));
        expect(
          AdHelper.bannerFor(platform, release: true),
          '$publisher/$banner',
        );
        expect(
          AdHelper.bannerFor(platform, release: false),
          'ca-app-pub-3940256099942544/$demo',
        );
      },
    );
  }
}
