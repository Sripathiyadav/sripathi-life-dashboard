import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/models/work_day.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/home_widget.dart';

/// One day of the month as a little widget. A wide one names what is on that
/// day, a narrow one shows a dot for each.
class DayTile extends StatelessWidget {
  const DayTile({
    super.key,
    required this.day,
    required this.isToday,
    required this.isInMonth,
    required this.work,
    required this.dates,
    required this.plans,
    required this.onTap,
  });

  final String day;
  final bool isToday;

  /// False for the days of the months before and after.
  final bool isInMonth;

  /// Null when you did not work.
  final WorkDay? work;
  final List<FixedDate> dates;
  final List<PlanEvent> plans;
  final VoidCallback onTap;

  /// From this width on, there is room for text.
  static const _textFrom = 84.0;
  static const _maxDots = 4;

  @override
  Widget build(BuildContext context) {
    final work = this.work;
    final count = dates.length + plans.length;
    final colors = [
      for (final date in dates) Color(date.color),
      for (final plan in plans)
        plan.done ? AppColors.textFaint : AppColors.accent,
    ];
    return Semantics(
      button: true,
      label:
          '${longDate(day)}, '
          '${count == 1 ? '1 entry' : '$count entries'}'
          '${work == null
              ? ''
              : work.isHalf
              ? ', half work day'
              : ', work day'}',
      excludeSemantics: true,
      onTap: onTap,
      child: Opacity(
        opacity: isInMonth ? 1 : 0.5,
        child: LayoutBuilder(
          builder: (context, box) {
            final hasText = box.maxWidth >= _textFrom;
            return GlassBox(
              radius: hasText ? 18 : 14,
              padding: EdgeInsets.all(hasText ? 8 : 4),
              tint: work != null
                  ? Color(DayMode.work.accentBackground)
                  : isToday
                  ? AppColors.accent.withValues(alpha: 0.2)
                  : null,
              onTap: onTap,
              child: hasText
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 4,
                      children: [
                        Row(
                          children: [
                            _Number(day: day, isToday: isToday),
                            if (work != null)
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: _WorkMark(isHalf: work.isHalf),
                                ),
                              ),
                          ],
                        ),
                        Expanded(
                          child: count == 0
                              ? const SizedBox()
                              : FitRows(
                                  minHeight: 17,
                                  maxHeight: 19,
                                  rows: [
                                    for (final date in dates)
                                      GlanceRow(
                                        date.title,
                                        dot: Color(date.color),
                                      ),
                                    for (final plan in plans)
                                      GlanceRow(
                                        plan.title, // the time is in the details
                                        dot: AppColors.accent,
                                        done: plan.done,
                                      ),
                                  ],
                                ),
                        ),
                      ],
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        spacing: 4,
                        children: [
                          _Number(day: day, isToday: isToday),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 2,
                            children: [
                              // Keeps the numbers of all days on one line.
                              if (colors.isEmpty) const SizedBox(height: 5),
                              if (work != null)
                                _WorkMark(isHalf: work.isHalf, size: 10),
                              for (final color in colors.take(_maxDots))
                                CircleAvatar(
                                  radius: 2.5,
                                  backgroundColor: color,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _WorkMark extends StatelessWidget {
  const _WorkMark({required this.isHalf, this.size = 15});

  final bool isHalf;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.work, size: size, color: Color(DayMode.work.accentLight)),
      if (isHalf)
        Text(
          ' ½',
          style: AppText.small.copyWith(
            fontSize: size,
            height: 1,
            color: Color(DayMode.work.accentLight),
          ),
        ),
    ],
  );
}

class _Number extends StatelessWidget {
  const _Number({required this.day, required this.isToday});

  final String day;
  final bool isToday;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: isToday ? AppColors.accent : null,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      '${dayOfMonth(day)}',
      style: AppText.strong.copyWith(
        height: 1.3,
        color: isToday ? AppColors.onAccent : null,
      ),
    ),
  );
}
