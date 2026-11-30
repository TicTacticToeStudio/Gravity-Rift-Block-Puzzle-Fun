import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdBannerWidget extends StatefulWidget {
  const AdBannerWidget({super.key});

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  // Official Google Test Ad Unit ID for Android Banner Ads.
  static const String _testAdUnitId = 'ca-app-pub-3940256099942544/6300978111';

  // TODO: Replace with your REAL AdMob Banner Unit ID.
  static const String _realAdUnitId = 'ca-app-pub-5744404739240380/1490258093';

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    // Use test ads in debug mode, real ads in release mode.
    final adUnitId = kDebugMode ? _testAdUnitId : _realAdUnitId;

    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('Ad failed to load: $error');
        },
      ),
    );
    _bannerAd!.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _bannerAd == null) {
      // Placeholder while loading
      return Container(
        height: 50,
        color: Colors.transparent,
      );
    }
    return Container(
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}