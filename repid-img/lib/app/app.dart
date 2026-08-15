import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../features/monetization/services/admob_service.dart';
import '../features/settings/providers/settings_controller.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class PhotoCompressorApp extends StatefulWidget {
  final SettingsController settingsController;

  const PhotoCompressorApp({super.key, required this.settingsController});

  @override
  State<PhotoCompressorApp> createState() => _PhotoCompressorAppState();
}

class _PhotoCompressorAppState extends State<PhotoCompressorApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Attempt App Open on launch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdMobService.instance.showAppOpenIfEligible();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AdMobService.instance.showAppOpenIfEligible();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settingsController,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: widget.settingsController.settings.themeMode,
          initialRoute: '/',
          onGenerateRoute: (settings) =>
              AppRouter.generateRoute(settings, widget.settingsController),
        );
      },
    );
  }
}
