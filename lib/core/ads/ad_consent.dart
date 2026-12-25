import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_helper.dart';

class AdConsent extends ChangeNotifier {
  static final instance = AdConsent();

  bool allowed = false;
  bool busy = false;
  bool failed = false;
  bool optionsRequired = false;
  int revision = 0;

  Future<void> refresh({bool review = false}) async {
    if (busy || !AdHelper.isSupportedPlatform) return;
    busy = true;
    allowed = false;
    failed = false;
    revision++;
    notifyListeners();
    try {
      await collect(review);
      allowed = await canRequest();
      failed = !allowed;
    } catch (_) {
      failed = true;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @protected
  Future<bool> canRequest() => ConsentInformation.instance.canRequestAds();

  @protected
  Future<void> collect(bool review) async {
    final info = ConsentInformation.instance;
    if (review) {
      await ConsentForm.showPrivacyOptionsForm(_checkForm);
    } else {
      final update = Completer<void>();
      info.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () => update.complete(),
        (error) => update.completeError(error),
      );
      await update.future.timeout(const Duration(seconds: 15));
      optionsRequired =
          await info.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      await ConsentForm.loadAndShowConsentFormIfRequired(_checkForm);
    }
  }

  void _checkForm(FormError? error) {
    if (error != null) throw error;
  }
}
