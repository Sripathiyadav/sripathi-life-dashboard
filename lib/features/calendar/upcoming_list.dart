import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/rules/calendar_rules.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/list_widgets.dart';

/// Everything that comes up, in the order of the dates, across all months.
class UpcomingList extends StatelessWidget {
  const UpcomingList({
    super.key,
    required this.today,
    required this.items,
    required this.onTap,
    required this.onToggleDone,
  });

  final String today;
  final List<UpcomingItem> items;
  final ValueChanged<UpcomingItem> onTap;
  final ValueChanged<PlanEvent> onToggleDone;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, item) in items.indexed) ...[
        if (i == 0 || monthOf(items[i - 1].date) != monthOf(item.date))
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpace.l, bottom: 5),
            child: CardHeading(monthName(monthOf(item.date))),
          ),
        _row(item),
      ],
    ],
  );

  Widget _row(UpcomingItem item) {
    final plan = item.plan;
    final repeat = plan == null ? '' : repeatText(plan);
    return ListRow(
      item.title,
      sub: [
        shortDate(item.date),
        if (item.time.isNotEmpty) item.time,
        if (repeat.isNotEmpty) repeat,
        if (item.phone != null) 'iPhone',
      ].join(', '),
      end: daysAheadText(daysBetween(today, item.date)),
      endColor: item.fixed == null ? null : AppColors.accent,
      onTap: () => onTap(item),
      // Repeating plans are not ticked off.
      trailing: plan == null || repeat.isNotEmpty
          ? null
          : IconButton(
              onPressed: () => onToggleDone(plan),
              tooltip: 'Mark ${plan.title} as done',
              iconSize: 20,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.radio_button_unchecked),
            ),
    );
  }
}
