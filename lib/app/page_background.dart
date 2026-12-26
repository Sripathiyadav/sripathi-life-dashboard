import 'package:flutter/material.dart';

import '../shared/widgets/app_page.dart';
import 'theme/app_theme.dart';

/// The picture behind a page: a Greek or Roman figure in front of a burgundy
/// moon, above a carved frieze. The README names the museum pieces.
class PageBackground extends StatelessWidget {
  const PageBackground({super.key, required this.path});

  /// The address of the open page.
  final String path;

  static const _folder = 'assets/images/backgrounds';
  static const _friezeHeight = 120.0;

  /// The figure of a page. All others have the helmet.
  static const _figures = {
    '/calendar': 'head',
    '/goals': 'hercules',
    '/projects': 'hero',
    '/exams': 'mars',
    '/jobs': 'hero',
    '/uni': 'head',
    '/money': 'mars',
    '/habits': 'hercules',
    '/weekly': 'head',
  };

  @override
  Widget build(BuildContext context) {
    final figure = _figures[path] ?? 'helmet';
    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // The pictures are black at the edges, so they need no border.
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Image.asset(
              '$_folder/$figure.jpg',
              key: ValueKey(figure),
              height: double.infinity,
              width: double.infinity,
              fit: BoxFit.fitHeight,
              alignment: Alignment(AppPage.isWide(context) ? 0.5 : 0, 0),
              excludeFromSemantics: true,
            ),
          ),
          const Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: double.infinity,
              height: _friezeHeight,
              child: Image(
                image: AssetImage('$_folder/frieze.jpg'),
                repeat: ImageRepeat.repeatX,
                fit: BoxFit.fitHeight,
                opacity: AlwaysStoppedAnimation(0.5),
                excludeFromSemantics: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
