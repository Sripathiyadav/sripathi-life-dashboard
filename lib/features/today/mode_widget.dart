import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/rules/work_day_rules.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/home_widget.dart';

/// The three kinds of day, and the work days of this year.
class ModeWidget extends StatelessWidget {
  const ModeWidget({
    super.key,
    required this.selected,
    required this.workYear,
    required this.isWorkDay,
    required this.onSelect,
  });

  final DayMode? selected;
  final WorkYear workYear;

  /// Whether today is marked as a work day.
  final bool isWorkDay;
  final ValueChanged<DayMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final selected = this.selected;
    return HomeWidget(
      title: selected == null
          ? "What's today?"
          // The day started in Work by itself.
          : selected == DayMode.work && !isWorkDay
          ? 'Working today? Tap Work Day'
          : "What's today? · max ${maxXpFor(selected)} XP",
      trailing: Text(
        '💼 ${workDaysText(workYear.used)} / $workDaysPerYear',
        semanticsLabel:
            '${workDaysText(workYear.used)} of $workDaysPerYear work days used '
            'in ${workYear.name}',
        style: AppText.small,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (final mode in DayMode.values)
            Expanded(
              child: _ModeButton(
                mode: mode,
                selected: mode == selected,
                onTap: () => onSelect(mode),
              ),
            ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final DayMode mode;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (mode) {
    DayMode.work => Icons.work_outline,
    DayMode.free => Icons.wb_sunny_outlined,
    DayMode.exam => Icons.school_outlined,
  };

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? Color(mode.accentBackground) : AppColors.raised,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.box),
        side: BorderSide(
          color: selected ? Color(mode.accent) : AppColors.raisedLine,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Icon(
                _icon,
                size: 22,
                color: selected ? Color(mode.accentLight) : AppColors.textMuted,
              ),
              Text(
                mode.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppText.small.copyWith(
                  fontWeight: FontWeight.w500,
                  color: selected ? Color(mode.accentLight) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
