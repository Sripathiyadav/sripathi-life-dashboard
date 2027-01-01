import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../shared/widgets/app_page.dart';
import 'app_controller.dart';
import 'app_header.dart';
import 'app_router.dart';
import 'phone_widget_controller.dart';
import 'sync_controller.dart';
import 'theme/app_theme.dart';

/// The frame around every page: the page itself and the menu, which
/// is at the top of a wide screen and at the bottom of a phone.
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
    // Starts the new day at midnight, also when the app stays open, and shows
    // the daily reminder.
    _clock = Timer.periodic(const Duration(seconds: 30), (_) => _checkClock());
  }

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    if (old.path == widget.path) return;
    // An open sheet belongs to the page that was left.
    final navigator = Navigator.of(context, rootNavigator: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (navigator.mounted) navigator.popUntil((route) => route.isFirst);
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // These start with the app.
    ref.read(syncControllerProvider);
    ref.read(phoneWidgetControllerProvider);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkClock();
  }

  Future<void> _checkClock() async {
    final controller = ref.read(appControllerProvider.notifier);
    await controller.refreshDay();
    controller.remind();
    if (mounted) ref.read(syncControllerProvider.notifier).retry();
  }

  void _open(AppDestination page) {
    setState(() => _moreOpen = false);
    context.go(page.path);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = AppPage.isWide(context);
    return Scaffold(
      body: Column(
        children: [
          if (isWide) LaptopHeader(path: widget.path, onOpen: _open),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Its own container, or the page would hide the menu from
                // screen readers.
                Semantics(container: true, child: widget.child),
                // A tap next to the open menu closes it.
                if (_moreOpen && !isWide)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _moreOpen = false),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide ? null : _bottomBar(),
    );
  }

  Widget _bottomBar() {
    final inMore = moreDestinations.any((page) => page.path == widget.path);
    return Material(
      color: AppColors.card,
      shape: Border(top: BorderSide(color: AppColors.line)),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.s,
                vertical: AppSpace.xs,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_moreOpen) _MoreMenu(path: widget.path, onOpen: _open),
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
                        icon: Icons.more_horiz,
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

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.accent : AppColors.textMuted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.box),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 55),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpace.xs,
              children: [
                Icon(icon, size: 22, color: color),
                FittedBox(
                  child: Text(
                    label,
                    style: AppText.small.copyWith(
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: active ? FontWeight.w600 : null,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The pages behind "More", two per row.
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.path, required this.onOpen});

  final String path;
  final ValueChanged<AppDestination> onOpen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.m,
      AppSpace.m,
      AppSpace.m,
      AppSpace.xs,
    ),
    child: LayoutBuilder(
      builder: (context, box) => Wrap(
        spacing: AppSpace.s,
        runSpacing: AppSpace.s,
        children: [
          for (final page in moreDestinations)
            SizedBox(
              width: (box.maxWidth - AppSpace.s) / 2,
              child: OutlinedButton(
                onPressed: () => onOpen(page),
                style: OutlinedButton.styleFrom(
                  foregroundColor: page.path == path ? AppColors.accent : null,
                  backgroundColor: page.path == path ? AppColors.tint : null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.m,
                    vertical: AppSpace.s,
                  ),
                ),
                child: Row(
                  spacing: AppSpace.s,
                  children: [
                    Icon(page.icon, size: 21),
                    Expanded(child: Text(page.label)),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
