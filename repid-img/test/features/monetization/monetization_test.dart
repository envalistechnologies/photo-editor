import 'package:flutter_test/flutter_test.dart';
import 'package:repidimg/features/monetization/config/ad_config.dart';
import 'package:repidimg/features/monetization/services/full_screen_ad_coordinator.dart';

void main() {
  group('AdConfig Unit Tests', () {
    test('Returns test ad unit IDs when useTestAds is true', () {
      expect(AdConfig.bannerAdUnitId, contains('3940256099942544'));
      expect(AdConfig.nativeAdUnitId, contains('3940256099942544'));
      expect(AdConfig.interstitialAdUnitId, contains('3940256099942544'));
      expect(AdConfig.rewardedAdUnitId, contains('3940256099942544'));
      expect(AdConfig.appOpenAdUnitId, contains('3940256099942544'));
    });
  });

  group('FullScreenAdCoordinator Unit Tests', () {
    late FullScreenAdCoordinator coordinator;

    setUp(() {
      coordinator = FullScreenAdCoordinator.instance;
    });

    test('Initial state allows interstitial and app open ads', () {
      expect(coordinator.isShowingFullScreenAd, isFalse);
      expect(coordinator.canShowInterstitial, isTrue);
      expect(coordinator.canShowAppOpen, isTrue);
    });

    test('notifyAdOpened sets isShowingFullScreenAd to true', () {
      coordinator.notifyAdOpened();
      expect(coordinator.isShowingFullScreenAd, isTrue);
      expect(coordinator.canShowInterstitial, isFalse);
      expect(coordinator.canShowAppOpen, isFalse);
    });

    test(
      'notifyInterstitialClosed sets lastInterstitialTime and releases lock',
      () {
        coordinator.notifyInterstitialClosed();
        expect(coordinator.isShowingFullScreenAd, isFalse);
        expect(coordinator.lastInterstitialTime, isNotNull);
        // Cooldown enforced immediately after closing
        expect(coordinator.canShowInterstitial, isFalse);
      },
    );
  });
}
