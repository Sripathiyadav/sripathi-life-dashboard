import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/calendar/calendar_view.dart';
import '../features/content/content_view.dart';
import '../features/exams/exams_view.dart';
import '../features/goals/goals_view.dart';
import '../features/habits/habits_view.dart';
import '../features/jobs/jobs_view.dart';
import '../features/money/money_view.dart';
import '../features/projects/projects_view.dart';
import '../features/settings/settings_view.dart';
import '../features/today/today_view.dart';
import '../features/uni/uni_view.dart';
import '../features/weekly/weekly_view.dart';
import 'app_shell.dart';

/// One page of the app: its web address, its tab and its screen.
class AppDestination {
  const AppDestination(this.path, this.icon, this.label, this.view);

  final String path;
  final IconData icon;
  final String label;
  final Widget view;
}

/// The tabs in the bar at the bottom.
const mainDestinations = [
  AppDestination('/', Icons.bolt_outlined, 'Today', TodayView()),
  AppDestination(
    '/calendar',
    Icons.calendar_month_outlined,
    'Calendar',
    CalendarView(),
  ),
  AppDestination('/goals', Icons.flag_outlined, 'Goals', GoalsView()),
  AppDestination(
    '/projects',
    Icons.layers_outlined,
    'Projects',
    ProjectsView(),
  ),
  AppDestination('/exams', Icons.school_outlined, 'Exams', ExamsView()),
];

/// The pages behind "More".
const moreDestinations = [
  AppDestination('/jobs', Icons.work_outline, 'Jobs', JobsView()),
  AppDestination('/uni', Icons.account_balance_outlined, 'Uni', UniView()),
  AppDestination(
    '/money',
    Icons.account_balance_wallet_outlined,
    'Money',
    MoneyView(),
  ),
  AppDestination(
    '/habits',
    Icons.emoji_events_outlined,
    'Habits',
    HabitsView(),
  ),
  AppDestination('/content', Icons.movie_outlined, 'Content', ContentView()),
  AppDestination(
    '/weekly',
    Icons.nightlight_outlined,
    'Weekly review',
    WeeklyView(),
  ),
  AppDestination(
    '/settings',
    Icons.settings_outlined,
    'Settings',
    SettingsView(),
  ),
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
