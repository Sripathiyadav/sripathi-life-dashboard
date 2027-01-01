import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/list_widgets.dart';

/// A to-do on one line. The whole line can be tapped.
class TickRow extends StatelessWidget {
  const TickRow({
    super.key,
    required this.text,
    required this.done,
    required this.onTap,
    this.note = '',
    this.isMain = false,
    this.trailing,
  });

  final String text;
  final bool done;
  final VoidCallback onTap;

  /// Smaller, below [text].
  final String note;

  /// The one thing that matters today.
  final bool isMain;

  /// Not part of [onTap].
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final row = MergeSemantics(
      child: Semantics(
        checked: done,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpace.s),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: rowHeight(context)),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: note.isEmpty ? 6 : 8),
              child: Row(
                spacing: AppSpace.m,
                children: [
                  TickBox(done: done),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        Text(
                          text,
                          style: (isMain ? AppText.strong : AppText.body)
                              .copyWith(
                                color: done ? AppColors.textMuted : null,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                        ),
                        if (note.isNotEmpty) Text(note, style: AppText.small),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return trailing == null
        ? row
        : Row(
            children: [
              Expanded(child: row),
              trailing!,
            ],
          );
  }
}

class TickBox extends StatelessWidget {
  const TickBox({super.key, required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) => Container(
    width: 18,
    height: 18,
    decoration: BoxDecoration(
      color: done ? AppColors.accentFill : null,
      borderRadius: BorderRadius.circular(AppRadius.tick),
      border: done ? null : Border.all(color: AppColors.tickBox, width: 1.5),
    ),
    child: done
        ? const Icon(Icons.check, size: 14, color: AppColors.onAccent)
        : null,
  );
}

/// Lines next to the round plus: the lowest ones end before it.
class RowsBesidePlus extends StatelessWidget {
  const RowsBesidePlus(this.rows, {super.key});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in rows.indexed)
        i < rows.length - 2
            ? row
            : Padding(
                padding: const EdgeInsets.only(
                  right: PlusButton.size + AppSpace.m,
                ),
                child: row,
              ),
    ],
  );
}
