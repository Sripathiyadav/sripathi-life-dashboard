import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../shared/widgets/app_page.dart';
import 'app_controller.dart';
import 'app_router.dart';
import 'phone_widget_controller.dart';
import 'sync_controller.dart';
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
    return Stack(
      fit: StackFit.expand,
      children: [
        const _ForestBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: isWide
              ? Row(
                  children: [
                    _SideMenu(path: widget.path, onOpen: _open),
                    Expanded(
                      // Its own container, or the page would hide the menu
                      // from screen readers.
                      child: Semantics(container: true, child: widget.child),
                    ),
                  ],
                )
              : Stack(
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
          bottomNavigationBar: isWide ? null : _bottomBar(),
        ),
      ],
    );
  }

  Widget _bottomBar() {
    final inMore = moreDestinations.any((page) => page.path == widget.path);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppPage.maxWidth),
          child: _GlassPanel(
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
    );
  }
}

/// The snowy forest behind every page. Made by tool/forest.py.
class _ForestBackground extends StatelessWidget {
  const _ForestBackground();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.background,
      image: DecorationImage(
        image: AssetImage('assets/images/forest.jpg'),
        fit: BoxFit.cover,
        // Takes the blue out of the photo.
        colorFilter: ColorFilter.mode(Colors.grey, BlendMode.saturation),
        alignment: Alignment(0.35, 0),
      ),
    ),
    // Darker towards the bottom, so the text stays easy to read.
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x800B0B0C), Color(0xCC0B0B0C)],
        ),
      ),
    ),
  );
}

/// Frosted glass that blurs what moves behind it.
class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(AppRadius.card);
    return ClipRRect(
      borderRadius: corners,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          color: AppColors.cardEnd.withValues(alpha: 0.75),
          shape: RoundedRectangleBorder(
            borderRadius: corners,
            side: const BorderSide(color: AppColors.cardLine),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// All pages in a menu on the left, for wide screens.
class _SideMenu extends StatelessWidget {
  const _SideMenu({required this.path, required this.onOpen});

  final String path;
  final ValueChanged<AppDestination> onOpen;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 8, 20),
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 190,
          child: _GlassPanel(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 2,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 14),
                    child: Row(
                      spacing: 10,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppColors.accentFill,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.bolt,
                            size: 18,
                            color: AppColors.onAccent,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Sri OS',
                            style: AppText.title.copyWith(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final page in [...mainDestinations, ...moreDestinations])
                    _SideMenuItem(
                      page: page,
                      active: page.path == path,
                      onTap: () => onOpen(page),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _SideMenuItem extends StatelessWidget {
  const _SideMenuItem({
    required this.page,
    required this.active,
    required this.onTap,
  });

  final AppDestination page;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? Colors.white : AppColors.textMuted;
    return Semantics(
      button: true,
      selected: active,
      label: page.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: active ? AppColors.track : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.box),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              spacing: 12,
              children: [
                Icon(page.icon, size: 18, color: color),
                Expanded(
                  child: Text(
                    page.label,
                    style: AppText.body.copyWith(color: color),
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
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            spacing: 4,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: active ? AppColors.accentFill : Colors.transparent,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: active ? AppColors.onAccent : AppColors.textSoft,
                ),
              ),
              FittedBox(
                child: Text(
                  label,
                  style: AppText.small.copyWith(
                    fontWeight: active ? FontWeight.w600 : null,
                    color: active ? AppColors.accentLight : AppColors.textMuted,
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
                  padding: const EdgeInsets.all(12),
                ),
                child: Row(
                  spacing: 10,
                  children: [
                    Icon(page.icon, size: 18),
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
