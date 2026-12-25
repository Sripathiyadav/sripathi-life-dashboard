import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// The frame of every page: a scrolling column, as wide as a phone. On a wide
/// screen the page fills the window, and [secondColumn] moves next to
/// [firstColumn] instead of below it.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.title,
    this.subtitle,
    required this.firstColumn,
    this.secondColumn = const [],
    this.fillsWidth = false,
  });

  final String? title;
  final String? subtitle;
  final List<Widget> firstColumn;
  final List<Widget> secondColumn;

  /// For a page that uses the whole width by itself, such as the calendar.
  final bool fillsWidth;

  static const maxWidth = 512.0;
  static const _wideMaxWidth = 1560.0;

  /// A single column gets no wider than this, so lines stay easy to read.
  static const _wideSingleWidth = 860.0;

  /// From this width on, pages have two columns and the menu is on the left.
  static const wideFrom = 1000.0;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideFrom;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final subtitle = this.subtitle;
    final wide = isWide(context);
    final twoColumns = secondColumn.isNotEmpty && wide;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: twoColumns || fillsWidth
                  ? _wideMaxWidth
                  : wide
                  ? _wideSingleWidth
                  : maxWidth,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                20,
                wide ? 20 : 12,
                // The bar at the bottom floats over the page.
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (title != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(title, style: AppText.title),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle,
                            style: AppText.small.copyWith(
                              color: AppColors.textSoft,
                            ),
                          ),
                      ],
                    ),
                  if (twoColumns)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 16,
                      children: [
                        Expanded(child: _Column(firstColumn)),
                        Expanded(child: _Column(secondColumn)),
                      ],
                    )
                  else ...[
                    ...firstColumn,
                    ...secondColumn,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Column extends StatelessWidget {
  const _Column(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: children,
  );
}
