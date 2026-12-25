import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../features/calendar/calendar_view.dart';
import '../features/content/content_view.dart';
import '../features/exams/exams_view.dart';
import '../features/goals/goals_view.dart';
import '../features/habits/habits_view.dart';
import '../features/projects/projects_view.dart';
import '../features/settings/settings_view.dart';
import '../features/today/today_view.dart';
import '../features/weekly/weekly_view.dart';
import 'app_shell.dart';

/// One page of the app: its web address, its tab and its screen.
class AppDestination {
  const AppDestination(this.path, this.icon, this.label, this.view);

  final String path;
  final String icon;
  final String label;
  final Widget view;
}

/// The tabs in the bar at the bottom.
const mainDestinations = [
  AppDestination('/', '⚡', 'Today', TodayView()),
  AppDestination('/calendar', '🗓️', 'Week', CalendarView()),
  AppDestination('/goals', '🎯', 'Goals', GoalsView()),
  AppDestination('/projects', '📦', 'Projects', ProjectsView()),
  AppDestination('/exams', '📚', 'Exams', ExamsView()),
];

/// The pages behind "More".
const moreDestinations = [
  AppDestination('/habits', '🏆', 'Habits', HabitsView()),
  AppDestination('/content', '📱', 'Content', ContentView()),
  AppDestination('/weekly', '🌙', 'Weekly review', WeeklyView()),
  AppDestination('/settings', '⚙️', 'Settings', SettingsView()),
];

GoRouter createRouter() => GoRouter(
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(path: state.uri.path, child: child),
      routes: [
        for (final page in [...mainDestinations, ...moreDestinations])
          GoRoute(
            path: page.path,
            pageBuilder: (context, state) =>
                NoTransitionPage(key: state.pageKey, child: page.view),
          ),
      ],
    ),
  ],
  // An unknown address opens Today.
  onException: (context, state, router) => router.go('/'),
);
