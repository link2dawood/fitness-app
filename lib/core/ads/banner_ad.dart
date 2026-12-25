import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_helper.dart';
import 'ad_consent.dart';

class BannerAdView extends StatelessWidget {
  const BannerAdView({super.key});

  @override
  Widget build(BuildContext context) {
    final consent = AdConsent.instance;
    return ListenableBuilder(
      listenable: consent,
      builder: (_, _) => consent.allowed
          ? _ApprovedBanner(key: ValueKey(consent.revision))
          : const SizedBox.shrink(),
    );
  }
}

class _ApprovedBanner extends StatefulWidget {
  const _ApprovedBanner({required super.key});

  @override
  State<_ApprovedBanner> createState() => _BannerAdViewState();
}

class _BannerAdViewState extends State<_ApprovedBanner> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    if (AdHelper.isSupportedPlatform) _loadBanner();
  }

  Future<void> _loadBanner() async {
    try {
      await AdHelper.initialize();
      if (!mounted ||
          !AdConsent.instance.allowed ||
          widget.key != ValueKey(AdConsent.instance.revision)) {
        return;
      }
      await _createBanner().load();
    } catch (error) {
      debugPrint('Fitness Pro banner unavailable: $error');
    }
  }

  BannerAd _createBanner() {
    return BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _bannerAd = ad as BannerAd;
            _isLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint(
            'Fitness Pro banner failed: ${error.code} ${error.message}',
          );
          ad.dispose();
        },
      ),
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _bannerAd == null) return const SizedBox.shrink();

    return SizedBox(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
