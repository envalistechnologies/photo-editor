import 'package:flutter/material.dart';
import '../../features/navigation/presentation/screens/main_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/compress/presentation/screens/select_photos_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/providers/settings_controller.dart';
import '../../features/tools/presentation/screens/tool_coming_soon_screen.dart';
import '../../features/tools/models/tool_definition.dart';
import '../../features/pdf/presentation/screens/image_to_pdf_screen.dart';
import '../../core/models/workflow_mode.dart';

class AppRouter {
  static Route<dynamic> generateRoute(
    RouteSettings settings,
    SettingsController settingsController,
  ) {
    if (settings.name?.startsWith('/tools/') ?? false) {
      if (settings.name == '/tools/image-to-pdf') {
        return MaterialPageRoute(builder: (_) => const ImageToPdfScreen());
      }

      final tool = settings.arguments as ToolDefinition?;
      if (tool != null) {
        return MaterialPageRoute(
          builder: (_) => ToolComingSoonScreen(tool: tool),
        );
      }
    }

    switch (settings.name) {
      case '/':
        if (!settingsController.settings.onboardingCompleted) {
          return MaterialPageRoute(
            builder: (_) => OnboardingScreen(controller: settingsController),
          );
        }
        return MaterialPageRoute(
          builder: (_) => MainScreen(settingsController: settingsController),
        );
      case '/onboarding':
        return MaterialPageRoute(
          builder: (_) => OnboardingScreen(controller: settingsController),
        );
      case '/settings':
        return MaterialPageRoute(
          builder: (_) => SettingsScreen(controller: settingsController),
        );
      case '/select_photos':
        final args = settings.arguments;
        ToolDefinition? initialTool;
        WorkflowMode mode = WorkflowMode.compress;
        if (args is ToolDefinition) {
          initialTool = args;
        } else if (args is WorkflowMode) {
          mode = args;
        }
        return MaterialPageRoute(
          builder: (_) => SelectPhotosScreen(
            mode: mode,
            initialTool: initialTool,
            settingsController: settingsController,
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
