import 'package:flutter/material.dart';

import '../shared/widgets/app_page.dart';
import 'theme/app_theme.dart';

/// The picture behind a page: an inked fighter in front of a burgundy moon.
class PageBackground extends StatelessWidget {
  const PageBackground({super.key, required this.path});

  /// The address of the open page.
  final String path;

  /// The fighter of a page. All others have the one with the raised fists.
  static const _fighters = {
    '/calendar': 'master',
    '/goals': 'champion',
    '/projects': 'punch',
    '/exams': 'kick',
    '/jobs': 'punch',
    '/uni': 'master',
    '/money': 'champion',
    '/habits': 'kick',
    '/weekly': 'master',
  };

  @override
  Widget build(BuildContext context) {
    final fighter = _fighters[path] ?? 'guard';
    return ColoredBox(
      color: AppColors.background,
      // The pictures are black at the edges, so they need no border.
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: Image.asset(
          'assets/images/backgrounds/$fighter.jpg',
          key: ValueKey(fighter),
          height: double.infinity,
          width: double.infinity,
          fit: BoxFit.fitHeight,
          alignment: Alignment(AppPage.isWide(context) ? 0.5 : 0, 0),
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
