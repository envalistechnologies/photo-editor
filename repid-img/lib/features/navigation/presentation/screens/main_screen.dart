import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../home/presentation/widgets/add_images_bottom_sheet.dart';
import '../../../history/presentation/screens/favorites_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../settings/providers/settings_controller.dart';
import '../../../tools/presentation/screens/tools_screen.dart';

class MainScreen extends StatefulWidget {
  final SettingsController settingsController;

  const MainScreen({super.key, required this.settingsController});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(
        onNavigateToTools: () {
          setState(() {
            _currentIndex = 1; // Switch to Tools tab
          });
        },
      ),
      const ToolsScreen(),
      const SizedBox.shrink(), // Placeholder for center + button
      FavoritesScreen(
        onExploreTools: () {
          setState(() {
            _currentIndex = 1; // Switch to Tools tab
          });
        },
      ),
      SettingsScreen(controller: widget.settingsController),
    ];
  }

  void _onItemTapped(int index) {
    if (index == 2) {
      // Center + button tapped: open AddImagesBottomSheet
      AddImagesBottomSheet.show(context);
      return;
    }

    if (_currentIndex == index) return;

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
          });
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex == 2 ? 0 : _currentIndex,
          children: _screens,
        ),
        floatingActionButton: Container(
          width: 56,
          height: 56,
          margin: const EdgeInsets.only(top: 24),
          child: FloatingActionButton(
            onPressed: () => AddImagesBottomSheet.show(context),
            backgroundColor: AppColors.primary,
            elevation: 4,
            shape: const CircleBorder(),
            child: const Icon(Icons.add, size: 28, color: Colors.white),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onItemTapped,
          backgroundColor: isDark
              ? AppColors.surfaceDark
              : AppColors.surfaceLight,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          elevation: 8,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined),
              activeIcon: Icon(Icons.grid_view),
              label: 'Tools',
            ),
            BottomNavigationBarItem(icon: SizedBox(height: 24), label: ''),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline),
              activeIcon: Icon(Icons.favorite),
              label: 'Favorites',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
