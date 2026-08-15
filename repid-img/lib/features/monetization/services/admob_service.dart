import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../config/ad_config.dart';
import 'full_screen_ad_coordinator.dart';

class AdMobService extends ChangeNotifier {
  static final AdMobService instance = AdMobService._internal();
  AdMobService._internal();

  bool _isInitialized = false;
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  AppOpenAd? _appOpenAd;

  bool get isInitialized => _isInitialized;
  bool get isInterstitialReady => _interstitialAd != null;
  bool get isRewardedReady => _rewardedAd != null;
  bool get isAppOpenReady => _appOpenAd != null;

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      notifyListeners();

      // Preload ads in background
      preloadInterstitial();
      preloadRewarded();
      preloadAppOpen();
    } catch (e) {
      debugPrint('AdMob initialization failed: $e');
    }
  }

  // --- Interstitial Ad ---
  void preloadInterstitial() {
    if (!_isInitialized || _interstitialAd != null) return;

    InterstitialAd.load(
      adUnitId: AdConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          notifyListeners();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed to load: ${error.message}');
          _interstitialAd = null;
        },
      ),
    );
  }

  Future<bool> showInterstitialIfEligible() async {
    if (!_isInitialized || _interstitialAd == null) return false;
    final coordinator = FullScreenAdCoordinator.instance;
    if (!coordinator.canShowInterstitial) return false;

    final ad = _interstitialAd!;
    _interstitialAd = null; // Consume ad

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        coordinator.notifyAdOpened();
      },
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        coordinator.notifyInterstitialClosed();
        preloadInterstitial(); // Preload next
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        coordinator.notifyInterstitialClosed();
        preloadInterstitial();
      },
    );

    await ad.show();
    return true;
  }

  // --- Rewarded Ad ---
  void preloadRewarded() {
    if (!_isInitialized || _rewardedAd != null) return;

    RewardedAd.load(
      adUnitId: AdConfig.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          notifyListeners();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded ad failed to load: ${error.message}');
          _rewardedAd = null;
        },
      ),
    );
  }

  Future<bool> showRewardedAd({
    required OnUserEarnedRewardCallback onReward,
  }) async {
    if (!_isInitialized || _rewardedAd == null) return false;
    final coordinator = FullScreenAdCoordinator.instance;
    if (coordinator.isShowingFullScreenAd) return false;

    final ad = _rewardedAd!;
    _rewardedAd = null;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        coordinator.notifyAdOpened();
      },
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        coordinator.notifyRewardedClosed();
        preloadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        coordinator.notifyRewardedClosed();
        preloadRewarded();
      },
    );

    await ad.show(onUserEarnedReward: onReward);
    return true;
  }

  // --- App Open Ad ---
  void preloadAppOpen() {
    if (!_isInitialized || _appOpenAd != null) return;

    AppOpenAd.load(
      adUnitId: AdConfig.appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          notifyListeners();
        },
        onAdFailedToLoad: (error) {
          debugPrint('App Open ad failed to load: ${error.message}');
          _appOpenAd = null;
        },
      ),
    );
  }

  Future<bool> showAppOpenIfEligible() async {
    if (!_isInitialized || _appOpenAd == null) return false;
    final coordinator = FullScreenAdCoordinator.instance;
    if (!coordinator.canShowAppOpen) return false;

    final ad = _appOpenAd!;
    _appOpenAd = null;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        coordinator.notifyAdOpened();
      },
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        coordinator.notifyAppOpenClosed();
        preloadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        coordinator.notifyAppOpenClosed();
        preloadAppOpen();
      },
    );

    await ad.show();
    return true;
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
    _appOpenAd?.dispose();
    super.dispose();
  }
}
