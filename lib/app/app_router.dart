import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/calendar/calendar_view.dart';
import '../features/content/content_view.dart';
import '../features/exams/exams_view.dart';
import '../features/goals/goals_view.dart';
import '../features/habits/habits_view.dart';
import '../features/jobs/jobs_view.dart';
import '../features/journal/journal_view.dart';
import '../features/money/money_view.dart';
import '../features/projects/projects_view.dart';
import '../features/settings/settings_view.dart';
import '../features/today/today_view.dart';
import '../features/uni/uni_view.dart';
import '../features/weekly/weekly_view.dart';
import 'app_shell.dart';

/// One page of the app: its web address, its tab and its screen.
class AppDestination {
  const AppDestination(
    this.path,
    this.icon,
    this.label,
    this.view, {
    this.isInLaptopMenu = false,
  });

  final String path;
  final IconData icon;
  final String label;
  final Widget view;

  /// For a page behind "More": a wide screen has room for it in the menu.
  final bool isInLaptopMenu;
}

/// The tabs at the bottom of a phone, and the first ones in the menu of a wide
/// screen.
const mainDestinations = [
  AppDestination('/', Icons.wb_sunny_outlined, 'Today', TodayView()),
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
  AppDestination(
    '/money',
    Icons.account_balance_wallet_outlined,
    'Money',
    MoneyView(),
    isInLaptopMenu: true,
  ),
  AppDestination('/journal', Icons.edit_outlined, 'Journal', JournalView()),
  AppDestination('/jobs', Icons.work_outline, 'Jobs', JobsView()),
  AppDestination('/uni', Icons.account_balance_outlined, 'Uni', UniView()),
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
