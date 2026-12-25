import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/day_mode.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/work_day_rules.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/progress_widgets.dart';
import '../../shared/widgets/sheet.dart';

/// How many of the work days a visa allows are used. A tap shows them by month
/// and explains the count.
class WorkDaysWidget extends StatelessWidget {
  const WorkDaysWidget(this.year, {super.key});

  final WorkYear year;

  /// From here on the days that are left stand out.
  static const _fewLeft = 20;

  static const _help =
      'Choose Work Day on Today, or tap a day in the calendar. More than 4 '
      'hours count as a full day, up to 4 hours as a half one.\n\n'
      'This is the simple count. The official one can be lower: a week can '
      'count as 2.5 days instead, during the lecture period if you work up to '
      '20 hours in it, and outside of it whatever the hours. Student jobs at '
      'the university do not count at all. Your immigration office has the '
      'last word.';

  @override
  Widget build(BuildContext context) {
    final color = year.over > 0
        ? AppColors.redLight
        : year.left <= _fewLeft
        ? AppColors.amberLight
        : AppColors.textSoft;
    return GlassBox(
      onTap: () => openSheet(
        context,
        (_, _) => SheetContent(
          title: 'Work days ${year.name}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              for (final MapEntry(key: month, value: days)
                  in year.byMonth.entries)
                GlanceRow(
                  monthName(month),
                  dot: Color(DayMode.work.accent),
                  end: workDaysText(days),
                ),
              const Text(_help, style: AppText.body),
            ],
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text(
                '💼 Work days ${year.name} · '
                '${workDaysText(year.used)} of $workDaysPerYear',
                style: AppText.label.copyWith(fontSize: 13),
              ),
              Text(
                year.over > 0
                    ? '${workDaysText(year.over)} too many'
                    : '${workDaysText(year.left)} left',
                style: AppText.small.copyWith(color: color),
              ),
            ],
          ),
          ProgressBar(
            percent: percentOf(year.used, workDaysPerYear),
            color: Color(DayMode.work.accent),
          ),
        ],
      ),
    );
  }
}
