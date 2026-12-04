import 'package:api_pocket/shared/widgets/app_bottom_navigation.dart';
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
    return AppBottomNavigation(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
    );
  }
}
