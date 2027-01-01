import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/appearance.dart';
import '../shared/widgets/app_page.dart';
import 'app_controller.dart';
import 'app_router.dart';
import 'theme/app_theme.dart';

class SriOsApp extends ConsumerStatefulWidget {
  const SriOsApp({super.key});

  @override
  ConsumerState<SriOsApp> createState() => _SriOsAppState();
}

class _SriOsAppState extends ConsumerState<SriOsApp> {
  final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  /// Light or dark, as chosen under Settings.
  Brightness _brightnessOf(BuildContext context) => switch (ref.watch(
    appControllerProvider.select((data) => data.appearance),
  )) {
    Appearance.automatic => MediaQuery.platformBrightnessOf(context),
    Appearance.light => Brightness.light,
    Appearance.dark => Brightness.dark,
  };

  /// [AppColors] are not part of any widget, so nothing notices by itself that
  /// they changed.
  static void _drawAgain(Element element) {
    element.markNeedsBuild();
    element.visitChildren(_drawAgain);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = _brightnessOf(context);
    final palette = brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
    if (AppColors.palette != palette) {
      AppColors.palette = palette;
      (context as Element).visitChildren(_drawAgain);
    }
    return MaterialApp.router(
      title: '⚡ Sri OS',
      debugShowCheckedModeBanner: false,
      color: AppColors.background, // the bar of the browser
      theme: AppTheme.of(brightness, isWide: AppPage.isWide(context)),
      themeAnimationDuration: Duration.zero,
      routerConfig: _router,
    );
  }
}
