import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Default navigation mode: standard 6-destination bottom NavigationBar
/// always visible, tap-to-switch, with amber secondary alert badge on Alerts.
class FitxBottomNavBar extends StatelessWidget {
  const FitxBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.activeAlertCount,
    required this.onTap,
  });

  final int currentIndex;
  final int activeAlertCount;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: FitxColors.surface,
        border: Border(
          top: BorderSide(color: FitxColors.border, width: 1),
        ),
      ),
      child: NavigationBar(
        selectedIndex: currentIndex.clamp(0, 5),
        onDestinationSelected: onTap,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.layers_outlined),
            selectedIcon: Icon(Icons.layers_rounded),
            label: 'Plan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center_rounded),
            label: 'Log',
          ),
          const NavigationDestination(
            icon: Icon(Icons.show_chart_rounded),
            selectedIcon: Icon(Icons.show_chart_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: activeAlertCount,
              isLabelVisible: activeAlertCount > 0,
              backgroundColor: FitxColors.danger,
              textColor: FitxColors.background,
              child: const Icon(Icons.notifications_none_outlined),
            ),
            selectedIcon: Badge.count(
              count: activeAlertCount,
              isLabelVisible: activeAlertCount > 0,
              backgroundColor: FitxColors.danger,
              textColor: FitxColors.background,
              child: const Icon(Icons.notifications_rounded),
            ),
            label: 'Alerts',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
