import 'package:flutter/material.dart';

import '../routes/app_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.currentIndex, required this.child});
  final int currentIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final routes = [AppRoute.dashboard, AppRoute.tasks, AppRoute.cycling, AppRoute.analytics, AppRoute.profile];
    return Scaffold(
      body: SafeArea(child: child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => Navigator.pushReplacementNamed(context, routes[index]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.check_circle_rounded), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.directions_bike_rounded), label: 'Ride'),
          NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'Stats'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
