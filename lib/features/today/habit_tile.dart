import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/habit.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/item_icons.dart';

typedef HabitCallback = void Function(Habit habit);

/// One habit with its tick box. The whole row can be tapped.
class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.done,
    required this.onTap,
  });

  final Habit habit;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        checked: done,
        child: Opacity(
          opacity: done ? 0.75 : 1,
          child: Material(
            color: done ? AppColors.accentBackground : AppColors.raised,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.box),
              side: BorderSide(
                color: done
                    ? AppColors.accent.withValues(alpha: 0.33)
                    : AppColors.raisedLine,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  spacing: 12,
                  children: [
                    TickBox(done: done),
                    ItemIcon(habitIcon(habit.id)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.label,
                            style: AppText.body.copyWith(
                              fontWeight: FontWeight.w500,
                              color: done ? AppColors.textMuted : null,
                              decoration: done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          Text(habit.note, style: AppText.small),
                        ],
                      ),
                    ),
                    Pill(
                      '+${habit.xp}',
                      color: done ? AppColors.accentLight : AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TickBox extends StatelessWidget {
  const TickBox({super.key, required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      color: done ? AppColors.accent : null,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(
        color: done ? AppColors.accent : AppColors.textFaint,
        width: 1.5,
      ),
    ),
    child: done
        ? const Icon(Icons.check, size: 14, color: AppColors.onAccent)
        : null,
  );
}
