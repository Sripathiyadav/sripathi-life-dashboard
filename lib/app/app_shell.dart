import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../shared/widgets/app_page.dart';
import 'app_controller.dart';
import 'app_router.dart';
import 'theme/app_theme.dart';

/// The frame around every page: the page itself and the bar at the bottom.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.path, required this.child});

  /// The address of the open page.
  final String path;
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  Timer? _clock;
  var _moreOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Starts the new day at midnight, also when the app stays open.
    _clock = Timer.periodic(const Duration(seconds: 30), (_) => _refreshDay());
  }

  @override
  void dispose() {
    _clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshDay();
  }

  void _refreshDay() => ref.read(appControllerProvider.notifier).refreshDay();

  void _open(AppDestination page) {
    setState(() => _moreOpen = false);
    context.go(page.path);
  }

  @override
  Widget build(BuildContext context) {
    final inMore = moreDestinations.any((page) => page.path == widget.path);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          // A tap next to the open menu closes it.
          if (_moreOpen)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _moreOpen = false),
            ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.cardLine)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppPage.maxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_moreOpen) _MoreMenu(onOpen: _open),
                  Row(
                    children: [
                      for (final page in mainDestinations)
                        _Tab(
                          icon: page.icon,
                          label: page.label,
                          active: page.path == widget.path,
                          onTap: () => _open(page),
                        ),
                      _Tab(
                        icon: '➕',
                        label: 'More',
                        active: _moreOpen || inMore,
                        onTap: () => setState(() => _moreOpen = !_moreOpen),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Opacity(
          opacity: active ? 1 : 0.6,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              spacing: 4,
              children: [
                Text(icon, style: const TextStyle(fontSize: 16, height: 1)),
                FittedBox(
                  child: Text(
                    label,
                    style: AppText.small.copyWith(
                      fontWeight: active ? FontWeight.w600 : null,
                      color: active
                          ? AppColors.purpleLight
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The pages behind "More", two per row.
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.onOpen});

  final ValueChanged<AppDestination> onOpen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
    child: LayoutBuilder(
      builder: (context, constraints) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final page in moreDestinations)
            SizedBox(
              width: (constraints.maxWidth - 8) / 2,
              child: OutlinedButton(
                onPressed: () => onOpen(page),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  backgroundColor: AppColors.card,
                  padding: const EdgeInsets.all(12),
                ),
                child: Text('${page.icon}  ${page.label}'),
              ),
            ),
        ],
      ),
    ),
  );
}
