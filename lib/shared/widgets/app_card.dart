import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// The dark box that most things sit in.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.label,
    this.lineColor = AppColors.cardLine,
    this.color = AppColors.card,
    this.barColor,
    this.faded = false,
  });

  final Widget child;

  /// A small heading above [child].
  final String? label;
  final Color lineColor;
  final Color color;

  /// Draws a coloured bar along the left edge.
  final Color? barColor;

  /// For things that are finished or paused.
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    final barColor = this.barColor;
    return Opacity(
      opacity: faded ? 0.55 : 1,
      child: Material(
        color: color,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: lineColor),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: barColor == null
                ? null
                : Border(left: BorderSide(color: barColor, width: 3)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [if (label != null) SmallLabel(label), child],
            ),
          ),
        ),
      ),
    );
  }
}

/// The small capital heading above a field or a group.
class SmallLabel extends StatelessWidget {
  const SmallLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text.toUpperCase(), semanticsLabel: text, style: AppText.label),
  );
}
