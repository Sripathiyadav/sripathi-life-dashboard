import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

/// The burgundy pattern behind every page. It is drawn by tool/pattern.py.
class PageBackground extends StatelessWidget {
  const PageBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Image.asset(
        'assets/images/pattern.jpg',
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    );
  }
}
