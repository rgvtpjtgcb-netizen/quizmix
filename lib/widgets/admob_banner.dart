import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdMobBanner extends StatefulWidget {
  const AdMobBanner({super.key});

  @override
  State<AdMobBanner> createState() => _AdMobBannerState();
}

class _AdMobBannerState extends State<AdMobBanner> {
  BannerAd? _bannerAd;
  bool _loaded = false;
  bool _adsStarted = false;

  @override
  void initState() {
    super.initState();
    _requestConsent();
  }

  void _requestConsent() {
    final params = ConsentRequestParameters();

    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () {
        ConsentForm.loadAndShowConsentFormIfRequired((formError) async {
          if (formError != null) {
            debugPrint(
              'UMP form error ${formError.errorCode}: ${formError.message}',
            );
          }

          await _startAdsIfAllowed();
        });
      },
      (FormError error) async {
        debugPrint(
          'UMP consent error ${error.errorCode}: ${error.message}',
        );

        await _startAdsIfAllowed();
      },
    );
  }

  Future<void> _startAdsIfAllowed() async {
    if (_adsStarted) {
      return;
    }

    final canRequestAds =
        await ConsentInformation.instance.canRequestAds();

    if (!canRequestAds || !mounted) {
      return;
    }

    _adsStarted = true;

    await MobileAds.instance.initialize();

    if (!mounted) {
      return;
    }

    _loadBanner();
  }

  void _loadBanner() {
    final banner = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }

          setState(() {
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('AdMob banner failed: $error');
          ad.dispose();
        },
      ),
    );

    _bannerAd = banner;
    banner.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _bannerAd;

    if (!_loaded || banner == null) {
      return const SizedBox.shrink();
    }

    return Center(
      child: SizedBox(
        width: banner.size.width.toDouble(),
        height: banner.size.height.toDouble(),
        child: AdWidget(ad: banner),
      ),
    );
  }
}