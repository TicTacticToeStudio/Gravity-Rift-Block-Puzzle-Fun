import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class RewardedAdManager {
  static RewardedAd? _rewardedAd;
  static bool _isLoading = false;

  // Official Google Test Ad Unit ID for Android Rewarded Ads.
  static const String _testAdUnitId = 'ca-app-pub-3940256099942544/5224354917';

  // TODO: Replace with your REAL AdMob Rewarded Unit ID.
  static const String _realAdUnitId = 'ca-app-pub-5744404739240380/3078671939';

  // Initializes the manager and preloads the first rewarded ad.
  // The Mobile Ads SDK itself is initialized in main() so that RequestConfiguration
  // (test device IDs) is applied before any ads are loaded.
  static Future<void> initialize() async {
    loadAd();
  }

  static void loadAd() {
    if (_rewardedAd != null || _isLoading) return;
    _isLoading = true;

    // Use test ads in debug mode, real ads in release mode.
    final adUnitId = kDebugMode ? _testAdUnitId : _realAdUnitId;

    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isLoading = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint('RewardedAd failed to load: $error');
          _isLoading = false;
        },
      ),
    );
  }

  static void showAd({
    required VoidCallback onUserEarnedReward,
    required VoidCallback onAdDismissed,
    required VoidCallback onAdFailed,
  }) {
    // If the ad did not load in time, trigger the failure callback.
    if (_rewardedAd == null) {
      debugPrint('RewardedAd is not ready yet. Triggering fallback.');
      onAdFailed();
      loadAd(); // Try to load again in background.
      return;
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        loadAd();
        onAdDismissed();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        loadAd();
        onAdFailed(); // Trigger fallback if showing fails.
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        onUserEarnedReward();
      },
    );
    _rewardedAd = null;
  }
}