import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/work_day_rules.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import '../../shared/widgets/sheet.dart';

/// How many of the work days a visa allows are used. A tap shows them by month
/// and explains the count.
class WorkDaysCard extends StatelessWidget {
  const WorkDaysCard(this.year, {super.key});

  final WorkYear year;

  /// From here on the days that are left stand out.
  static const _fewLeft = 20;

  static const _help =
      'Tap Work on Today, or tap a day in the calendar. More than 4 '
      'hours count as a full day, up to 4 hours as a half one.\n\n'
      'This is the simple count. The official one can be lower: a week can '
      'count as 2.5 days instead, during the lecture period if you work up to '
      '20 hours in it, and outside of it whatever the hours. Student jobs at '
      'the university do not count at all. Your immigration office has the '
      'last word.';

  @override
  Widget build(BuildContext context) {
    final color = year.over > 0
        ? AppColors.red
        : year.left <= _fewLeft
        ? AppColors.accent
        : AppColors.textMuted;
    return AppSurface(
      child: InkWell(
        onTap: () => openSheet(
          context,
          (_, _) => SheetContent(
            title: 'Work days ${year.name}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpace.m,
              children: [
                if (year.byMonth.isNotEmpty)
                  RowList([
                    for (final MapEntry(key: month, value: days)
                        in year.byMonth.entries)
                      ListRow(monthName(month), end: workDaysText(days)),
                  ]),
                Text(_help, style: AppText.body),
              ],
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpace.m,
            children: [
              CardHeading(
                'Work days ${year.name}',
                trailing: Text(
                  year.over > 0
                      ? '${workDaysText(year.over)} too many'
                      : '${workDaysText(year.left)} left',
                  style: AppText.small.copyWith(color: color),
                ),
              ),
              ProgressBar(percent: percentOf(year.used, workDaysPerYear)),
              Text(
                '${workDaysText(year.used)} of $workDaysPerYear days used',
                style: AppText.small,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
