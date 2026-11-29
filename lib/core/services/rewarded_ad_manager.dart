import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class RewardedAdManager {
  static RewardedAd? _rewardedAd;
  static bool _isLoading = false;

  // Initializes the Mobile Ads SDK and preloads the first rewarded ad.
  // Must be awaited in main() so that any ad loaded afterwards is guaranteed
  // to have a fully initialized SDK behind it.
  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
    loadAd();
  }

  static void loadAd() {
    if (_rewardedAd != null || _isLoading) return;
    _isLoading = true;

    RewardedAd.load(
      // Official Google Test Ad Unit ID for Android Rewarded Ads.
      // TODO: replace with the production ad unit ID before publishing.
      adUnitId: 'ca-app-pub-3940256099942544/5224354917',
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