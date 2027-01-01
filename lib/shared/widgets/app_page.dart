import 'package:flutter/material.dart';

import '../../app/app_header.dart';
import '../../app/theme/app_theme.dart';

/// The frame of every page: its name, something to do next to it, and the
/// cards. On a phone it also has the header, which scrolls away with the page.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.title,
    this.subtitle = '',
    this.action,
    required this.children,
  });

  /// Null for Today, which starts with its cards.
  final String? title;
  final String subtitle;

  /// At the end of the title line, and below it on a phone.
  final Widget? action;
  final List<Widget> children;

  /// A page gets no wider than this, so that lines stay easy to read.
  static const maxWidth = 1560.0;
  static const _phoneMaxWidth = 620.0;

  /// From this width on, pages have columns and the menu is at the top.
  static const wideFrom = 1000.0;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideFrom;

  /// Left and right of a page and its header.
  static double sidePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= 1200
        ? AppSpace.xxl
        : width >= wideFrom
        ? AppSpace.xl
        : width >= 360
        ? AppSpace.l
        : AppSpace.m;
  }

  /// Between two cards.
  static double gap(BuildContext context) =>
      isWide(context) ? AppSpace.l : AppSpace.m;

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final side = sidePadding(context);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: wide ? maxWidth : _phoneMaxWidth,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                side,
                0,
                side,
                wide ? AppSpace.xl : AppSpace.l,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!wide) const PhoneHeader(),
                  if (title != null)
                    _Head(title: title!, subtitle: subtitle, action: action),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap(context),
                    children: children,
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

class _Head extends StatelessWidget {
  const _Head({required this.title, required this.subtitle, this.action});

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final names = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 3,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: AppText.number.copyWith(fontFeatures: [])),
        ),
        Text(
          subtitle,
          style: AppText.body.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
    return AppPage.isWide(context)
        ? Padding(
            padding: const EdgeInsets.only(top: AppSpace.m, bottom: AppSpace.l),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: AppSpace.l,
              children: [
                Expanded(child: names),
                ?action,
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.only(top: AppSpace.s, bottom: AppSpace.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.m,
              children: [names, ?action],
            ),
          );
  }
}

/// One column of [PageColumns].
class PageColumn {
  const PageColumn(this.children, {this.width = 1, this.grow});

  final List<Widget> children;

  /// Compared to the other columns.
  final double width;

  /// Which card gets the room that is left. Null for the last one.
  final int? grow;
}

/// Cards in columns of the same height. On a phone they are below each other.
class PageColumns extends StatelessWidget {
  const PageColumns(this.columns, {super.key});

  final List<PageColumn> columns;

  @override
  Widget build(BuildContext context) {
    final gap = AppPage.gap(context);
    if (!AppPage.isWide(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [for (final column in columns) ...column.children],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          for (final column in columns)
            Expanded(
              flex: (column.width * 1000).round(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: [
                  for (final (i, card) in column.children.indexed)
                    i == (column.grow ?? column.children.length - 1)
                        ? Expanded(child: card)
                        : card,
                ],
              ),
            ),
        ],
      ),
    );
  }
}
