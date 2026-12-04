import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

/// Material 3 bottom navigation bar for the Home dashboard.
class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: const [
        NavigationDestination(
          icon: Icon(EvaIcons.homeOutline),
          selectedIcon: Icon(EvaIcons.home),
          label: AppStrings.navHome,
        ),
        NavigationDestination(
          icon: Icon(EvaIcons.clockOutline),
          selectedIcon: Icon(EvaIcons.clock),
          label: AppStrings.navHistory,
        ),
        NavigationDestination(
          icon: Icon(EvaIcons.settingsOutline),
          selectedIcon: Icon(EvaIcons.settings),
          label: AppStrings.navSettings,
        ),
      ],
    );
  }
}
