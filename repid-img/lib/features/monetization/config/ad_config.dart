import 'package:flutter/foundation.dart';

class AdConfig {
  /// Use Google test ads during debug development to prevent account flags.
  static bool get useTestAds => kDebugMode;

  static const String androidAppId = 'ca-app-pub-7583323986111464~9484435860';

  // Production Unit IDs
  static const String _prodBannerId = 'ca-app-pub-7583323986111464/2883368490';
  static const String _prodNativeId = 'ca-app-pub-7583323986111464/2691796809';
  static const String _prodInterstitialId =
      'ca-app-pub-7583323986111464/6495310441';
  static const String _prodRewardedId =
      'ca-app-pub-7583323986111464/3813306787';
  static const String _prodAppOpenId = 'ca-app-pub-7583323986111464/6247898432';

  // Official Google Sample Test Unit IDs (Android)
  static const String _testBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testNativeId = 'ca-app-pub-3940256099942544/2247696110';
  static const String _testInterstitialId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testRewardedId =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _testAppOpenId = 'ca-app-pub-3940256099942544/9257395921';

  static String get bannerAdUnitId =>
      useTestAds ? _testBannerId : _prodBannerId;

  static String get nativeAdUnitId =>
      useTestAds ? _testNativeId : _prodNativeId;

  static String get interstitialAdUnitId =>
      useTestAds ? _testInterstitialId : _prodInterstitialId;

  static String get rewardedAdUnitId =>
      useTestAds ? _testRewardedId : _prodRewardedId;

  static String get appOpenAdUnitId =>
      useTestAds ? _testAppOpenId : _prodAppOpenId;

  // Placement switches
  static const bool enableBannerHome = true;
  static const bool enableBannerTools = true;
  static const bool enableBannerSettings = true;
  static const bool enableNativeHome = true;

  // Cooldowns
  static const Duration interstitialCooldown = Duration(minutes: 5);
  static const Duration appOpenFreshness = Duration(hours: 4);
}
