import 'package:flutter_test/flutter_test.dart';
import 'package:repidimg/features/settings/models/app_settings.dart';
import 'package:repidimg/features/settings/providers/settings_controller.dart';
import 'package:repidimg/features/settings/repositories/settings_repository.dart';

class FakeSettingsRepository extends SettingsRepository {
  AppSettings _settings = const AppSettings();

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }
}

void main() {
  group('Onboarding Preference & Settings Controller Tests', () {
    late SettingsController controller;
    late FakeSettingsRepository repository;

    setUp(() {
      repository = FakeSettingsRepository();
      controller = SettingsController(repository);
    });

    test('Default AppSettings has onboardingCompleted as false', () {
      expect(controller.settings.onboardingCompleted, isFalse);
    });

    test(
      'completeOnboarding sets onboardingCompleted to true and persists',
      () async {
        await controller.completeOnboarding();
        expect(controller.settings.onboardingCompleted, isTrue);

        final reloaded = await repository.loadSettings();
        expect(reloaded.onboardingCompleted, isTrue);
      },
    );
  });
}
