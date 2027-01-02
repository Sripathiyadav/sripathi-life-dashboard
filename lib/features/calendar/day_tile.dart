import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/phone_event.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/models/work_day.dart';
import '../../domain/rules/dates.dart';

/// One day of the month. On a wide screen it names what is on that day, on a
/// phone it shows a dot for each.
class DayTile extends StatelessWidget {
  const DayTile({
    super.key,
    required this.day,
    required this.hasText,
    required this.isToday,
    required this.isInMonth,
    required this.work,
    required this.dates,
    required this.plans,
    required this.phoneEvents,
    required this.onTap,
  });

  final String day;
  final bool hasText;
  final bool isToday;

  /// False for the days of the months before and after.
  final bool isInMonth;

  /// Null when you did not work.
  final WorkDay? work;
  final List<FixedDate> dates;
  final List<PlanEvent> plans;
  final List<PhoneEvent> phoneEvents;
  final VoidCallback onTap;

  static const _maxTexts = 3;
  static const _maxDots = 3;

  @override
  Widget build(BuildContext context) {
    final work = this.work;
    final count = dates.length + plans.length + phoneEvents.length;
    final number = _Number(day: day, isToday: isToday, isInMonth: isInMonth);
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
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpace.s),
        child: Padding(
          padding: hasText
              ? const EdgeInsets.fromLTRB(5, 8, 5, 8)
              : const EdgeInsets.symmetric(vertical: 5),
          child: hasText
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 5,
                  children: [
                    Row(
                      children: [
                        number,
                        const Spacer(),
                        if (work != null) _WorkMark(isHalf: work.isHalf),
                      ],
                    ),
                    ...[
                      for (final date in dates) _Chip(date.title),
                      for (final plan in plans)
                        _Chip(_named(plan.title, plan.time), done: plan.done),
                      for (final event in phoneEvents)
                        _Chip(_named(event.title, event.time)),
                    ].take(_maxTexts),
                    if (count > _maxTexts)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          '${count - _maxTexts} more',
                          style: AppText.small,
                        ),
                      ),
                  ],
                )
              : Column(
                  spacing: 3,
                  children: [
                    number,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 2,
                      children: [
                        if (work != null)
                          _WorkMark(isHalf: work.isHalf, size: 10),
                        for (var i = 0; i < count && i < _maxDots; i++)
                          CircleAvatar(
                            radius: 2.5,
                            backgroundColor: AppColors.accent,
                          ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  static String _named(String title, String time) =>
      time.isEmpty ? title : '$title, $time';
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, {this.done = false});

  final String text;
  final bool done;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.tint,
      borderRadius: BorderRadius.circular(AppSpace.s),
    ),
    child: Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: AppText.small.copyWith(
        color: done ? AppColors.textMuted : AppColors.accent,
        decoration: done ? TextDecoration.lineThrough : null,
      ),
    ),
  );
}

/// You worked on that day.
class _WorkMark extends StatelessWidget {
  const _WorkMark({required this.isHalf, this.size = 15});

  final bool isHalf;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.work_outline, size: size, color: AppColors.textMuted),
      if (isHalf)
        Text(
          '½',
          textScaler: TextScaler.noScaling,
          style: AppText.small.copyWith(fontSize: size, height: 1),
        ),
    ],
  );
}

class _Number extends StatelessWidget {
  const _Number({
    required this.day,
    required this.isToday,
    required this.isInMonth,
  });

  final String day;
  final bool isToday;
  final bool isInMonth;

  @override
  Widget build(BuildContext context) => Container(
    width: 27,
    height: 27,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: isToday ? AppColors.accentFill : null,
      shape: BoxShape.circle,
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '${dayOfMonth(day)}',
        style: (isToday ? AppText.strong : AppText.body).copyWith(
          height: 1.2,
          color: isToday
              ? AppColors.onAccent
              : isInMonth
              ? null
              : AppColors.textMuted,
        ),
      ),
    ),
  );
}
