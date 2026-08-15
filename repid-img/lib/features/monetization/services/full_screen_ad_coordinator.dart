import 'package:flutter/foundation.dart';
import '../config/ad_config.dart';

class FullScreenAdCoordinator extends ChangeNotifier {
  static final FullScreenAdCoordinator instance =
      FullScreenAdCoordinator._internal();
  FullScreenAdCoordinator._internal();

  bool _isShowingFullScreenAd = false;
  DateTime? _lastInterstitialTime;
  DateTime? _lastAppOpenTime;
  DateTime? _lastRewardedTime;

  bool get isShowingFullScreenAd => _isShowingFullScreenAd;
  DateTime? get lastInterstitialTime => _lastInterstitialTime;
  DateTime? get lastAppOpenTime => _lastAppOpenTime;
  DateTime? get lastRewardedTime => _lastRewardedTime;

  bool get canShowInterstitial {
    if (_isShowingFullScreenAd) return false;
    if (_lastInterstitialTime == null) return true;
    return DateTime.now().difference(_lastInterstitialTime!) >=
        AdConfig.interstitialCooldown;
  }

  bool get canShowAppOpen {
    if (_isShowingFullScreenAd) return false;
    if (_lastAppOpenTime == null) return true;
    return DateTime.now().difference(_lastAppOpenTime!) >=
        AdConfig.appOpenFreshness;
  }

  void notifyAdOpened() {
    _isShowingFullScreenAd = true;
    notifyListeners();
  }

  void notifyInterstitialClosed() {
    _isShowingFullScreenAd = false;
    _lastInterstitialTime = DateTime.now();
    notifyListeners();
  }

  void notifyAppOpenClosed() {
    _isShowingFullScreenAd = false;
    _lastAppOpenTime = DateTime.now();
    notifyListeners();
  }

  void notifyRewardedClosed() {
    _isShowingFullScreenAd = false;
    _lastRewardedTime = DateTime.now();
    notifyListeners();
  }
}
