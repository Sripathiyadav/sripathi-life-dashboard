import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import 'app_card.dart';
import 'form_widgets.dart';

/// How much room a widget takes on the [WidgetGrid], in cells, like the three
/// sizes on the iPhone's Home Screen.
enum WidgetSize {
  small(1, 1),
  medium(2, 1),
  large(2, 2);

  const WidgetSize(this.columns, this.rows);

  final int columns;
  final int rows;
}

/// One place on the [WidgetGrid].
class Spot {
  const Spot.small(this.child) : size = WidgetSize.small, topRight = false;
  const Spot.medium(this.child) : size = WidgetSize.medium, topRight = false;
  const Spot.large(this.child, {this.topRight = false})
    : size = WidgetSize.large;

  final WidgetSize size;

  /// Usually a [HomeWidget].
  final Widget child;

  /// Keeps the top right corner of the grid. On a phone, where a large widget
  /// is as wide as the screen, it stays in line with the others.
  final bool topRight;
}

/// Arranges widgets like the Home Screen does: every widget goes to the first
/// free place where it fits. A phone has 2 columns, larger screens have more.
class WidgetGrid extends StatelessWidget {
  const WidgetGrid(this.spots, {super.key});

  final List<Spot> spots;

  static const _gap = 12.0;

  /// Cells never get narrower than this, except in the 2 columns of a phone.
  static const _minWidth = 150.0;
  static const _minHeight = 150.0;
  static const _maxHeight = 205.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // An even number, so that the medium and large ones leave no holes.
      final pairs = (box.maxWidth + _gap) ~/ (2 * (_minWidth + _gap));
      final columns = math.max(1, pairs) * 2;
      final width = (box.maxWidth - _gap * (columns - 1)) / columns;
      // Larger text needs taller widgets.
      final textScale = MediaQuery.textScalerOf(context).scale(15) / 15;
      final height =
          width.clamp(_minHeight, _maxHeight) * math.max(1, textScale);

      final places = placesOf(spots, columns);
      final rows = [
        0,
        for (final (i, (row, _)) in places.indexed) row + spots[i].size.rows,
      ].reduce(math.max);
      return SizedBox(
        height: math.max(0, rows * (height + _gap) - _gap),
        child: Stack(
          children: [
            for (final (i, (row, column)) in places.indexed)
              Positioned(
                key: spots[i].child.key,
                left: column * (width + _gap),
                top: row * (height + _gap),
                width: spots[i].size.columns * (width + _gap) - _gap,
                height: spots[i].size.rows * (height + _gap) - _gap,
                child: spots[i].child,
              ),
          ],
        ),
      );
    },
  );

  /// The row and column of each of [spots] on a grid with [columns] columns.
  static List<(int, int)> placesOf(List<Spot> spots, int columns) {
    final taken = <(int, int)>{};
    List<(int, int)> cells(WidgetSize size, int row, int column) => [
      for (var r = row; r < row + size.rows; r++)
        for (var c = column; c < column + size.columns; c++) (r, c),
    ];

    (int, int) firstFree(WidgetSize size) {
      for (var row = 0; ; row++) {
        for (var column = 0; column <= columns - size.columns; column++) {
          if (!cells(size, row, column).any(taken.contains)) {
            return (row, column);
          }
        }
      }
    }

    final places = List.filled(spots.length, (0, 0));
    void place(int i, (int, int) at) {
      places[i] = at;
      taken.addAll(cells(spots[i].size, at.$1, at.$2));
    }

    bool isPinned(Spot spot) => spot.topRight && columns > spot.size.columns;
    for (final (i, spot) in spots.indexed) {
      if (isPinned(spot)) place(i, (0, columns - spot.size.columns));
    }
    for (final (i, spot) in spots.indexed) {
      if (!isPinned(spot)) place(i, firstFree(spot.size));
    }
    return places;
  }
}

/// A widget in the style of the Home Screen: a small title, and below it what
/// matters at a glance. A tap opens the rest.
class HomeWidget extends StatelessWidget {
  const HomeWidget({
    super.key,
    this.title,
    this.titleColor,
    this.trailing,
    this.tint,
    this.faded = false,
    this.onTap,
    required this.child,
  });

  final String? title;
  final Color? titleColor;

  /// At the end of the title line, such as a button.
  final Widget? trailing;

  /// Colours the glass, for a widget that has to stand out.
  final Color? tint;
  final bool faded;
  final VoidCallback? onTap;

  /// Gets all the room below the title.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return GlassBox(
      tint: tint,
      faded: faded,
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          if (title != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.label.copyWith(
                      fontSize: 13,
                      color: titleColor,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// A small widget with one number.
class NumberWidget extends StatelessWidget {
  const NumberWidget({
    super.key,
    required this.title,
    required this.value,
    this.caption = '',
    this.color = AppColors.text,
    this.captionColor,
    this.tint,
    this.onTap,
  });

  final String title;
  final String value;
  final String caption;
  final Color color;
  final Color? captionColor;
  final Color? tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => HomeWidget(
    title: title,
    tint: tint,
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: Text(
              value,
              maxLines: 1,
              style: AppText.number.copyWith(
                fontSize: 38,
                height: 1.15,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ),
        if (caption.isNotEmpty)
          Text(
            caption,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppText.small.copyWith(color: captionColor),
          ),
      ],
    ),
  );
}

/// A medium widget for one thing from a list, such as a project: a ring or an
/// emoji, its name, and a few lines about it.
class ItemWidget extends StatelessWidget {
  const ItemWidget({
    super.key,
    required this.leading,
    required this.title,
    required this.lines,
    this.trailing,
    this.tint,
    this.faded = false,
    this.onTap,
  });

  final Widget leading;
  final String title;

  /// Text and colour. A null colour is the normal one. The last ones are left
  /// out when there is no room.
  final List<(String, Color?)> lines;
  final Widget? trailing;
  final Color? tint;
  final bool faded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => HomeWidget(
    tint: tint,
    faded: faded,
    onTap: onTap,
    child: Row(
      spacing: 12,
      children: [
        leading,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.strong,
              ),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      for (final (i, (text, color)) in lines.indexed)
                        TextSpan(
                          text: i == 0 ? text : '\n$text',
                          style: TextStyle(color: color),
                        ),
                    ],
                  ),
                  overflow: TextOverflow.fade,
                  style: AppText.small.copyWith(height: 1.4),
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// As many of [rows] as fit, evenly spread. The last line counts the rest.
class FitRows extends StatelessWidget {
  const FitRows({
    super.key,
    required this.rows,
    this.minHeight = 22,
    this.maxHeight = 40,
  });

  final List<Widget> rows;

  /// The height a row needs at the normal text size.
  final double minHeight;
  final double maxHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context);
      final room = math.max(1, box.maxHeight ~/ scale.scale(minHeight));
      final all = rows.length <= room;
      final shown = all ? rows.length : room - 1;
      final height = math.min(
        box.maxHeight / math.max(1, all ? shown : shown + 1),
        scale.scale(maxHeight),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final row in [
            ...rows.take(shown),
            if (!all)
              Text(
                shown == 0
                    ? '${rows.length} entries'
                    : '+${rows.length - shown} more',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.small.copyWith(color: AppColors.accentLight),
              ),
          ])
            SizedBox(
              height: height,
              child: Align(alignment: Alignment.centerLeft, child: row),
            ),
        ],
      );
    },
  );
}

/// One line for [FitRows]: a dot, a text, and something short at the end.
class GlanceRow extends StatelessWidget {
  const GlanceRow(
    this.text, {
    super.key,
    this.end = '',
    this.dot,
    this.endColor,
    this.done = false,
  });

  final String text;
  final String end;
  final Color? dot;
  final Color? endColor;
  final bool done;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      if (dot != null) CircleAvatar(radius: 3.5, backgroundColor: dot),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.small.copyWith(
            color: done ? AppColors.textFaint : AppColors.textSoft,
            decoration: done ? TextDecoration.lineThrough : null,
          ),
        ),
      ),
      if (end.isNotEmpty)
        Text(end, style: AppText.small.copyWith(color: endColor)),
    ],
  );
}

/// Text that fills a widget and ends with "…" when it is too long.
class GlanceText extends StatelessWidget {
  const GlanceText(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const height = 1.4;
      final line =
          MediaQuery.textScalerOf(context).scale(AppText.small.fontSize!) *
          height;
      return Text(
        text,
        maxLines: math.max(1, box.maxHeight ~/ (line + 0.5)),
        overflow: TextOverflow.ellipsis,
        style: AppText.small.copyWith(
          height: height,
          color: color ?? AppColors.textSoft,
        ),
      );
    },
  );
}

/// A medium widget with a field to add something by its name.
class AddWidget extends StatelessWidget {
  const AddWidget({
    super.key,
    required this.title,
    required this.text,
    required this.hint,
    required this.onAdd,
  });

  final String title;
  final String text;
  final String hint;
  final ValueChanged<String> onAdd;

  @override
  Widget build(BuildContext context) => HomeWidget(
    title: title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: GlanceText(text)),
        QuickAddField(hint: hint, onAdd: onAdd),
      ],
    ),
  );
}
