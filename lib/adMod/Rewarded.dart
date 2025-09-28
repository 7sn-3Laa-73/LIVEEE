import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class RewardedAdManager {
  static final String rewardedAdId =
      'ca-app-pub-3940256099942544/5224354917'; // إعلان تجريبي

  static RewardedAd? _rewardedAd;
  static bool _isAdLoading = false;

  /// تحميل الإعلان
  static Future<void> loadRewardedAd() async {
    if (_isAdLoading) return;
    _isAdLoading = true;

    await RewardedAd.load(
      adUnitId: rewardedAdId,
      request: AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
          _isAdLoading = false;

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (RewardedAd ad) {
              ad.dispose();
              _rewardedAd = null;
              loadRewardedAd();
            },
            onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
              ad.dispose();
              _rewardedAd = null;
              loadRewardedAd();
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          _rewardedAd = null;
          _isAdLoading = false;
        },
      ),
    );
  }

  /// عرض الإعلان
  static void showRewardedAd({
    required BuildContext context,
    required VoidCallback onAdComplete,
    required VoidCallback onAdFailedOrDismissed, required Null Function() onAdWatched, required Null Function() onWithoutAds, required String channelName,
  }) {
    if (_rewardedAd != null) {
      _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          // المستخدم شاهد الإعلان للنهاية
          onAdComplete();
        },
      );

      // في حالة إغلاق الإعلان قبل الحصول على المكافأة
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _rewardedAd = null;
          loadRewardedAd();
          onAdFailedOrDismissed(); // هنا لو الإعلان اتقفل
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _rewardedAd = null;
          loadRewardedAd();
          onAdFailedOrDismissed(); // هنا لو الإعلان فشل
        },
      );
    } else {
      // لو مفيش إعلان متاح أصلاً
      onAdFailedOrDismissed();
    }
  }

  /// تنظيف
  static void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
  }
}
