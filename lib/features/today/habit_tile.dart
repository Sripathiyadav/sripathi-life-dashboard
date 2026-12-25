import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/models/habit.dart';
import '../../shared/widgets/info_widgets.dart';

typedef HabitCallback = void Function(Habit habit);

/// One habit with its tick box. The whole row can be tapped.
class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.mode,
    required this.done,
    required this.onTap,
  });

  final Habit habit;
  final DayMode mode;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Color(mode.accent);
    return MergeSemantics(
      child: Semantics(
        checked: done,
        child: Opacity(
          opacity: done ? 0.75 : 1,
          child: Material(
            color: done ? Color(mode.accentBackground) : AppColors.raised,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.box),
              side: BorderSide(
                color: done
                    ? accent.withValues(alpha: 0.33)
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
                    TickBox(done: done, color: accent),
                    Text(habit.icon, style: const TextStyle(fontSize: 16)),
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
                      color: done
                          ? Color(mode.accentLight)
                          : AppColors.textMuted,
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
  const TickBox({super.key, required this.done, required this.color});

  final bool done;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      color: done ? color : null,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: done ? color : AppColors.textFaint, width: 1.5),
    ),
    child: done
        ? const Icon(Icons.check, size: 14, color: AppColors.onAccent)
        : null,
  );
}
