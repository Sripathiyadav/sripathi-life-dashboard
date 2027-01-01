import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// The plain box that everything on a page is in: a heading, something short at
/// the end of that line, and the content below.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.title,
    this.titleColor,
    this.end = '',
    this.trailing,
    this.onAdd,
    this.addLabel = 'Add',
    this.hasRoomForAdd = false,
    this.padding = const EdgeInsets.all(AppSpace.l),
    required this.child,
  });

  final String? title;
  final Color? titleColor;

  /// A short text at the end of the heading, such as "2 of 10 done".
  final String end;

  /// Instead of [end], such as a button.
  final Widget? trailing;

  /// Shows the round plus. Every list you can add to has it, in the same place.
  final VoidCallback? onAdd;
  final String addLabel;

  /// True when [child] keeps the corner of the plus free by itself. Otherwise
  /// the plus gets its own room below it.
  final bool hasRoomForAdd;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final onAdd = this.onAdd;
    return AppSurface(
      child: Stack(
        // Gives the height of a stretched card to what is in it.
        fit: StackFit.passthrough,
        children: [
          Padding(
            padding: onAdd == null || hasRoomForAdd
                ? padding
                : padding.copyWith(
                    bottom: AppSpace.l + PlusButton.size + AppSpace.m * 2,
                  ),
            child: title == null
                ? child
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpace.m,
                    children: [
                      CardHeading(
                        title,
                        color: titleColor,
                        end: end,
                        trailing: trailing,
                      ),
                      child,
                    ],
                  ),
          ),
          if (onAdd != null)
            Positioned(
              right: AppSpace.l,
              bottom: AppSpace.l,
              child: PlusButton(label: addLabel, onTap: onAdd),
            ),
        ],
      ),
    );
  }
}

/// The surface of a card: one colour, a thin line, round corners and a soft
/// shadow.
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    this.radius = AppRadius.card,
    this.shadow,
    required this.child,
  });

  final double radius;

  /// [AppShadow.card] when null.
  final List<BoxShadow>? shadow;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: shadow ?? AppShadow.card,
    ),
    child: Material(
      color: AppColors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: AppColors.line),
      ),
      child: child,
    ),
  );
}

/// The first line of a card.
class CardHeading extends StatelessWidget {
  const CardHeading(
    this.text, {
    super.key,
    this.color,
    this.end = '',
    this.trailing,
  });

  final String text;
  final Color? color;
  final String end;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpace.m,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(text, style: AppText.strong.copyWith(color: color)),
        ),
      ),
      if (trailing != null) trailing! else if (end.isNotEmpty) EndText(end),
    ],
  );
}

/// A small text at the end of a line. A long one takes two lines instead of
/// pushing away what is before it.
class EndText extends StatelessWidget {
  const EndText(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width * 0.4,
    ),
    child: Text(
      text,
      textAlign: TextAlign.end,
      style: AppText.small.copyWith(color: color),
    ),
  );
}

/// The round burgundy plus.
class PlusButton extends StatelessWidget {
  const PlusButton({super.key, required this.label, required this.onTap});

  /// What it adds, such as "Add a goal".
  final String label;
  final VoidCallback onTap;

  static const size = 55.0;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Semantics(
      button: true,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: AppShadow.plus,
        ),
        child: Material(
          color: AppColors.accentFill,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: const SizedBox.square(
              dimension: size,
              child: Icon(Icons.add, size: 26, color: AppColors.onAccent),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The small heading above a field or a group.
class SmallLabel extends StatelessWidget {
  const SmallLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.s),
    child: Text(
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1),
      style: AppText.small,
    ),
  );
}

/// One number of a [StatsCard].
class Stat {
  const Stat(this.title, this.value, this.caption, {this.onTap});

  final String title;
  final String value;
  final String caption;
  final VoidCallback? onTap;
}

/// Numbers side by side in one box.
class StatsCard extends StatelessWidget {
  const StatsCard(this.stats, {super.key, this.columns});

  final List<Stat> stats;

  /// How many stand next to each other. Null for all of them.
  final int? columns;

  @override
  Widget build(BuildContext context) {
    final columns = this.columns ?? stats.length;
    return AppSurface(
      child: Column(
        children: [
          for (var i = 0; i < stats.length; i += columns)
            DecoratedBox(
              decoration: BoxDecoration(
                border: i == 0
                    ? null
                    : Border(top: BorderSide(color: AppColors.line)),
              ),
              child: Segments([
                for (final stat in stats.skip(i).take(columns))
                  Segment(
                    onTap: stat.onTap,
                    child: NumberBlock(
                      title: stat.title,
                      value: stat.value,
                      caption: stat.caption,
                    ),
                  ),
              ]),
            ),
        ],
      ),
    );
  }
}

/// One part of [Segments].
class Segment {
  const Segment({required this.child, this.onTap, this.isSelected, this.label});

  final Widget child;
  final VoidCallback? onTap;

  /// Null when it can't be selected.
  final bool? isSelected;

  /// For screen readers, when the texts are not enough.
  final String? label;
}

/// Parts of a card with the same width and a line between them.
class Segments extends StatelessWidget {
  const Segments(this.segments, {super.key});

  final List<Segment> segments;

  @override
  Widget build(BuildContext context) {
    // Less room at the sides when a phone has more than two.
    final isTight =
        segments.length > 2 && MediaQuery.sizeOf(context).width < 640;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, segment) in segments.indexed)
            Expanded(
              child: Ink(
                decoration: BoxDecoration(
                  color: segment.isSelected == true ? AppColors.tint : null,
                  border: i == 0
                      ? null
                      : Border(left: BorderSide(color: AppColors.line)),
                ),
                child: MergeSemantics(
                  child: Semantics(
                    button: segment.onTap != null,
                    selected: segment.isSelected,
                    label: segment.label,
                    child: InkWell(
                      onTap: segment.onTap,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTight ? AppSpace.m : AppSpace.l,
                          vertical: AppSpace.l,
                        ),
                        child: segment.child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A name, a big number, and what it counts.
class NumberBlock extends StatelessWidget {
  const NumberBlock({
    super.key,
    this.title = '',
    this.titleColor,
    this.titleIcon,
    required this.value,
    required this.caption,
  });

  final String title;
  final Color? titleColor;

  /// At the end of the title.
  final IconData? titleIcon;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    spacing: AppSpace.m,
    children: [
      if (title.isNotEmpty)
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: AppText.strong.copyWith(color: titleColor),
                ),
              ),
            ),
            if (titleIcon != null) Icon(titleIcon, size: 18, color: titleColor),
          ],
        ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpace.xs,
        children: [
          // Large amounts get smaller instead of ending with "…".
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, maxLines: 1, style: AppText.number),
          ),
          Text(caption, style: AppText.small),
        ],
      ),
    ],
  );
}

/// The line of the stars.
class StarCard extends StatelessWidget {
  const StarCard(this.text, {super.key, this.onTap, this.maxLines});

  final String text;
  final VoidCallback? onTap;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => LineCard(
    icon: Icons.star_outline,
    title: 'Star',
    onTap: onTap,
    child: Text(
      text,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: AppText.body.copyWith(color: AppColors.textMuted),
    ),
  );
}

/// A box of one line: an icon, a name, and [child] next to it.
class LineCard extends StatelessWidget {
  const LineCard({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppSurface(
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.l,
          vertical: 16,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.m,
          children: [
            Icon(icon, size: 21, color: AppColors.accent),
            Semantics(header: true, child: Text(title, style: AppText.strong)),
            Expanded(child: child),
          ],
        ),
      ),
    ),
  );
}

/// A small text at the end of a heading that opens the whole list.
class HeadingLink extends StatelessWidget {
  const HeadingLink(this.text, {super.key, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpace.s),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, style: AppText.small),
            Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    ),
  );
}
