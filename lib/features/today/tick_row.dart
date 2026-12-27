import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import 'habit_tile.dart';

/// A to-do on one line. The whole line can be tapped.
class TickRow extends StatelessWidget {
  const TickRow({
    super.key,
    required this.text,
    required this.done,
    required this.onTap,
    this.icon,
    this.end,
    this.maxLines = 1,
  });

  final String text;
  final bool done;
  final VoidCallback onTap;
  final Widget? icon;
  final String? end;

  /// Null for as many as the text needs.
  final int? maxLines;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      checked: done,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Row(
          spacing: 10,
          children: [
            TickBox(done: done),
            ?icon,
            Expanded(
              child: Text(
                text,
                maxLines: maxLines,
                overflow: maxLines == null ? null : TextOverflow.ellipsis,
                style: AppText.body.copyWith(
                  fontSize: 14,
                  color: done ? AppColors.textFaint : null,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            if (end != null) Text(end!, style: AppText.small),
          ],
        ),
      ),
    ),
  );
}
