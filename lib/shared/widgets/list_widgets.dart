import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import 'app_card.dart';
import 'app_page.dart';
import 'progress_widgets.dart';

/// How high a line of a list is. A finger needs more room than a mouse.
double rowHeight(BuildContext context) => AppPage.isWide(context) ? 33 : 44;

/// Something that can be tapped, with round corners while it is pressed. It
/// reaches a little further than its content.
class Tappable extends StatelessWidget {
  const Tappable({super.key, required this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => onTap == null
      ? child
      : MergeSemantics(
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppSpace.s),
              child: child,
            ),
          ),
        );
}

/// One line of a list: a text, a small one below it, and something short at the
/// end. Lists have no lines between them.
class ListRow extends StatelessWidget {
  const ListRow(
    this.text, {
    super.key,
    this.sub = '',
    this.subColor,
    this.end = '',
    this.endColor,
    this.endIcon,
    this.trailing,
    this.maxLines,
    this.onTap,
  });

  final String text;
  final String sub;
  final Color? subColor;
  final String end;
  final Color? endColor;

  /// Before [end].
  final IconData? endIcon;

  /// After everything else, such as a button. It is not part of [onTap].
  final Widget? trailing;
  final int? maxLines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Tappable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: rowHeight(context)),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: sub.isEmpty ? 6 : AppSpace.s),
          child: Row(
            spacing: AppSpace.m,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      text,
                      maxLines: maxLines,
                      overflow: maxLines == null ? null : TextOverflow.ellipsis,
                      style: AppText.body,
                    ),
                    if (sub.isNotEmpty)
                      Text(sub, style: AppText.small.copyWith(color: subColor)),
                  ],
                ),
              ),
              if (endIcon != null)
                Icon(
                  endIcon,
                  size: 16,
                  color: AppColors.accent,
                  semanticLabel: endIcon == Icons.check ? 'Done' : null,
                ),
              if (end.isNotEmpty) EndText(end, color: endColor),
            ],
          ),
        ),
      ),
    );
    return trailing == null
        ? row
        : Row(
            spacing: AppSpace.m,
            children: [
              Expanded(child: row),
              trailing!,
            ],
          );
  }
}

/// Lines right below each other.
class RowList extends StatelessWidget {
  const RowList(this.children, {super.key, this.empty = ''});

  final List<Widget> children;

  /// Shown when there are none.
  final String empty;

  @override
  Widget build(BuildContext context) => children.isEmpty
      ? EmptyText(empty)
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        );
}

/// Says what would be here.
class EmptyText extends StatelessWidget {
  const EmptyText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppText.body.copyWith(color: AppColors.textMuted));
}

/// A name with a bar below it, and small texts around them.
class ProgressLine extends StatelessWidget {
  const ProgressLine({
    super.key,
    required this.name,
    required this.percent,
    this.end = '',
    this.endColor,
    this.sub = '',
    this.subColor,
    this.subEnd = '',
    this.subEndColor,
    this.onTap,
  });

  final String name;
  final int percent;

  /// Next to the name.
  final String end;
  final Color? endColor;

  /// Below the bar, at both ends.
  final String sub;
  final Color? subColor;
  final String subEnd;
  final Color? subEndColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s,
      children: [
        _line(Text(name, style: AppText.body), end, endColor),
        ProgressBar(percent: percent),
        if (sub.isNotEmpty || subEnd.isNotEmpty)
          _line(
            Text(sub, style: AppText.small.copyWith(color: subColor)),
            subEnd,
            subEndColor,
          ),
      ],
    ),
  );

  Widget _line(Widget start, String end, Color? color) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: AppSpace.m,
    children: [
      Expanded(child: start),
      if (end.isNotEmpty) EndText(end, color: color),
    ],
  );
}

/// A cell of an [AppTable]. Null is the calm grey.
typedef Cell = (String text, Color? color);

/// Rows and columns with lines between the rows, for a wide screen.
class AppTable extends StatelessWidget {
  const AppTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.onTap,
  });

  /// The heading of each column and how wide it is compared to the others.
  final Map<String, int> columns;

  /// The first cell of each row is its name.
  final List<List<Cell>> rows;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    Widget row(List<Widget> cells) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, width) in columns.values.indexed)
          Expanded(
            flex: width,
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpace.m),
              child: cells[i],
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.m),
          child: row([
            for (final name in columns.keys) Text(name, style: AppText.small),
          ]),
        ),
        for (final (i, cells) in rows.indexed)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: Tappable(
              onTap: () => onTap(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.m),
                child: row([
                  for (final (column, (text, color)) in cells.indexed)
                    Text(
                      text,
                      style: column == 0
                          ? AppText.strong
                          : AppText.body.copyWith(
                              color: color ?? AppColors.textMuted,
                            ),
                    ),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}
