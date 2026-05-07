import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/workout_provider.dart';
import 'screens/home_screen.dart';
import 'screens/recovery_screen.dart';
import 'screens/sessions_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/workout_screen.dart';
import 'theme/app_theme.dart';

class WorkoutTrackerApp extends ConsumerWidget {
  const WorkoutTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(mainTabIndexProvider);

    return MaterialApp(
      title: 'Smart Workout',
      theme: buildDarkTheme(),
      themeMode: ThemeMode.dark,
      home: Scaffold(
        body: IndexedStack(
          index: tab,
          children: const [
            HomeScreen(),
            WorkoutScreen(),
            StatsScreen(),
            RecoveryScreen(),
            SessionsScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) {
            ref.read(mainTabIndexProvider.notifier).state = i;
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.fitness_center_outlined),
              selectedIcon: Icon(Icons.fitness_center),
              label: 'Workout',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Stats',
            ),
            NavigationDestination(
              icon: Icon(Icons.spa_outlined),
              selectedIcon: Icon(Icons.spa),
              label: 'Recovery',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_outline),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Sessions',
            ),
          ],
        ),
      ),
    );
  }
}
