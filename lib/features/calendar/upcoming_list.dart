import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/rules/calendar_rules.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';

/// Everything that comes up, in the order of the dates, across all months.
class UpcomingList extends StatelessWidget {
  const UpcomingList({
    super.key,
    required this.today,
    required this.items,
    required this.maxHeight,
    required this.onPlan,
    required this.onToggleDone,
    required this.onFixed,
  });

  final String today;
  final List<UpcomingItem> items;

  /// Longer lists scroll. Null for a list as long as it needs to be.
  final double? maxHeight;
  final ValueChanged<UpcomingItem> onPlan;
  final ValueChanged<PlanEvent> onToggleDone;

  /// Opens the page of an exam, a deadline or an interview.
  final ValueChanged<FixedDate> onFixed;

  @override
  Widget build(BuildContext context) {
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (items.isEmpty)
          const Text(
            'Nothing yet. Tap a day or + to add a plan. Exams, deadlines and '
            'interviews show up here by themselves.',
            style: AppText.small,
          ),
        for (final (i, item) in items.indexed) ...[
          if (i == 0 || monthOf(items[i - 1].date) != monthOf(item.date))
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 14, bottom: 2),
              child: Text(
                monthName(monthOf(item.date)),
                style: AppText.small.copyWith(color: AppColors.accentLight),
              ),
            ),
          _UpcomingRow(
            item: item,
            today: today,
            onTap: () => switch (item.fixed) {
              final fixed? => onFixed(fixed),
              null => onPlan(item),
            },
            onToggleDone: onToggleDone,
          ),
        ],
      ],
    );
    final maxHeight = this.maxHeight;
    return GlassBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SmallLabel('Upcoming · ${items.length}'),
          if (maxHeight == null)
            list
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight - 60),
              child: SingleChildScrollView(child: list),
            ),
        ],
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({
    required this.item,
    required this.today,
    required this.onTap,
    required this.onToggleDone,
  });

  final UpcomingItem item;
  final String today;
  final VoidCallback onTap;
  final ValueChanged<PlanEvent> onToggleDone;

  @override
  Widget build(BuildContext context) {
    final plan = item.plan;
    final fixed = item.fixed;
    final title = fixed?.title ?? plan!.title;
    final color = fixed == null ? AppColors.accent : Color(fixed.color);
    final repeat = plan == null ? '' : repeatText(plan);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.box),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          spacing: 12,
          children: [
            SizedBox(
              width: MediaQuery.textScalerOf(context).scale(34),
              child: Column(
                children: [
                  Text(
                    weekdayNames[weekdayOf(item.date)],
                    style: AppText.small.copyWith(height: 1.2),
                  ),
                  Text(
                    '${dayOfMonth(item.date)}',
                    style: AppText.number.copyWith(fontSize: 21, height: 1.2),
                  ),
                ],
              ),
            ),
            Container(
              width: 4,
              height: 34,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.body),
                  Text(
                    [
                      daysAheadText(daysBetween(today, item.date)),
                      if (plan != null && plan.time.isNotEmpty) plan.time,
                      if (repeat.isNotEmpty) repeat,
                    ].join(' · '),
                    style: AppText.small,
                  ),
                ],
              ),
            ),
            if (plan == null)
              const Icon(Icons.chevron_right, color: AppColors.textFaint)
            else if (repeat.isNotEmpty)
              const Padding(
                padding: EdgeInsets.all(5),
                child: Icon(Icons.repeat, size: 16, color: AppColors.textFaint),
              )
            else
              IconButton(
                onPressed: () => onToggleDone(plan),
                tooltip: 'Mark ${plan.title} as done',
                iconSize: 20,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.radio_button_unchecked),
              ),
          ],
        ),
      ),
    );
  }
}
