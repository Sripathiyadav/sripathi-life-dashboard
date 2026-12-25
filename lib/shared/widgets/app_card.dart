import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// The smoked glass box that most things sit in.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.label,
    this.lineColor = AppColors.cardLine,
    this.tint,
    this.barColor,
    this.faded = false,
  });

  final Widget child;

  /// A small heading above [child].
  final String? label;
  final Color lineColor;

  /// Colours the glass, for a card that has to stand out.
  final Color? tint;

  /// Draws a coloured bar along the left edge.
  final Color? barColor;

  /// For things that are finished or paused.
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    final barColor = this.barColor;
    final tint = this.tint ?? Colors.transparent;
    return Opacity(
      opacity: faded ? 0.72 : 1,
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: lineColor),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(tint, AppColors.card),
                Color.alphaBlend(tint, AppColors.cardEnd),
              ],
            ),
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

/// The small heading above a field or a group.
class SmallLabel extends StatelessWidget {
  const SmallLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1),
      style: AppText.label,
    ),
  );
}
