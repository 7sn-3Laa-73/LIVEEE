import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdManager {
  RewardedAd? _rewardedAd;
  bool _isRewardedAdLoaded = false;
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;

  // متغيرات لتتبع حالة إعلان Rewarded
  bool _rewardedAdFailed = false;
  String? _rewardedAdError;

  // ===================== Rewarded Ad =====================
  void loadRewardedAd() {
    RewardedAd.load(
      adUnitId: "ca-app-pub-7534402958097897/3279013145",
      request: AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
          _isRewardedAdLoaded = true;
          _rewardedAdFailed = false;
          _rewardedAdError = null;
        },
        onAdFailedToLoad: (LoadAdError error) {
          _isRewardedAdLoaded = false;
          _rewardedAdFailed = true;
          _rewardedAdError = error.message;
        },
      ),
    );
  }

  void showRewardedAd({
    required Function onEarnedReward,
    required Function onAdDismissed,
    required Function onAdFailed,
  }) {
    if (_isRewardedAdLoaded && _rewardedAd != null) {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          onAdDismissed();
          loadRewardedAd(); // إعادة تحميل الإعلان بعد العرض
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          _rewardedAdFailed = true;
          _rewardedAdError = error.message;
          ad.dispose();
          onAdFailed();
        },
      );

      _rewardedAd!.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          onEarnedReward();
        },
      );

      _rewardedAd = null;
      _isRewardedAdLoaded = false;
    } else {
      _rewardedAdFailed = true;
      _rewardedAdError = "الإعلان غير متاح حالياً";
      onAdFailed();
    }
  }

  bool get isRewardedAdLoaded => _isRewardedAdLoaded;
  bool get rewardedAdFailed => _rewardedAdFailed;
  String? get rewardedAdError => _rewardedAdError;

  // ===================== Banner Ad =====================
  void initBannerAd() {
    _bannerAd?.dispose();

    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          _isBannerAdLoaded = true;
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _isBannerAdLoaded = false;
        },
        onAdClosed: (ad) {
          ad.dispose();
          _isBannerAdLoaded = false;
        },
      ),
    );

    _bannerAd!.load();
  }

  Widget buildBannerAdWidget() {
    // إنشاء نسخة جديدة من BannerAd لكل عرض
    if (_isBannerAdLoaded && _bannerAd != null) {
      BannerAd ad = BannerAd(
        adUnitId: _bannerAd!.adUnitId,
        size: _bannerAd!.size,
        request: AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) {},
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
          },
        ),
      )..load();

      return Container(
        margin: EdgeInsets.symmetric(vertical: 8),
        height: 50,
        child: AdWidget(ad: ad),
      );
    } else {
      return SizedBox.shrink();
    }
  }

  void dispose() {
    _bannerAd?.dispose();
    _rewardedAd?.dispose();
  }

  bool get isBannerAdLoaded => _isBannerAdLoaded;
}
