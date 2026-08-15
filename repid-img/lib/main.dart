import 'package:flutter/material.dart';
import 'app/app.dart';
import 'features/history/services/favorites_service.dart';
import 'features/monetization/services/admob_service.dart';
import 'features/settings/providers/settings_controller.dart';
import 'features/settings/repositories/settings_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FavoritesService.instance.init();
  // Initialize AdMob in background asynchronously so startup is never blocked
  AdMobService.instance.init();

  final settingsRepository = SettingsRepository();
  final settingsController = SettingsController(settingsRepository);
  await settingsController.loadSettings();

  runApp(PhotoCompressorApp(settingsController: settingsController));
}
