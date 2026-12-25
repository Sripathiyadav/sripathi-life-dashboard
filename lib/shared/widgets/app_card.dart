import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// The smoked glass that every widget and card is made of.
class GlassBox extends StatelessWidget {
  const GlassBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = AppRadius.card,
    this.tint,
    this.faded = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  /// Colours the glass.
  final Color? tint;

  /// For things that are finished or paused.
  final bool faded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tint = this.tint ?? Colors.transparent;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: const BorderSide(color: AppColors.cardLine, width: 0.5),
    );
    final padded = Padding(padding: padding, child: child);
    return Opacity(
      opacity: faded ? 0.72 : 1,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: shape,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(tint, AppColors.card),
              Color.alphaBlend(tint, AppColors.cardEnd),
            ],
          ),
          shadows: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: onTap == null
              ? padded
              : Semantics(
                  button: true,
                  child: InkWell(onTap: onTap, child: padded),
                ),
        ),
      ),
    );
  }
}

/// Glass that grows with what is in it, for forms and long lists. What fits on
/// the grid is a `HomeWidget`.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.label});

  final Widget child;

  /// A small heading above [child].
  final String? label;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return GlassBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [if (label != null) SmallLabel(label), child],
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
