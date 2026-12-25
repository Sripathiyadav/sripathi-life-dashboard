import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';

/// One day as a square, like a small widget on the Home Screen. Its text grows
/// with the tile. What does not fit is counted in the last line.
class DayTile extends StatelessWidget {
  const DayTile({
    super.key,
    required this.day,
    required this.today,
    required this.side,
    required this.isOpen,
    required this.dates,
    required this.plans,
    required this.onTap,
    required this.onAdd,
  });

  final String day;
  final String today;

  /// Width and height.
  final double side;

  /// True while the details are shown below the tile.
  final bool isOpen;
  final List<FixedDate> dates;
  final List<PlanEvent> plans;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  /// The side at which the text has its normal size.
  static const _normalSide = 175.0;

  /// The padding of an [AppCard].
  static const _padding = 16.0;

  @override
  Widget build(BuildContext context) {
    final isToday = day == today;
    final isPast = day.compareTo(today) < 0;
    final name = '${weekdayNames[weekdayOf(day)]} ${dayOfMonth(day)}';
    final scale = (side / _normalSide).clamp(0.85, 1.25);
    final count = dates.length + plans.length;
    return SizedBox.square(
      dimension: side,
      child: Stack(
        children: [
          ExcludeSemantics(
            child: AppCard(
              lineColor: isToday || isOpen
                  ? AppColors.accent
                  : AppColors.cardLine,
              tint: isToday ? AppColors.accent.withValues(alpha: 0.16) : null,
              child: SizedBox(
                height: side - 2 * _padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isToday ? 'Today' : weekdayNames[weekdayOf(day)],
                      style: AppText.label.copyWith(
                        fontSize: 14 * scale,
                        height: 1.2,
                        color: isToday ? AppColors.accentLight : null,
                      ),
                    ),
                    Text(
                      '${dayOfMonth(day)}',
                      style: AppText.title.copyWith(
                        fontSize: 28 * scale,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: isPast ? AppColors.textFaint : null,
                      ),
                    ),
                    Expanded(
                      child: _Lines(
                        fontSize: 13 * scale,
                        lines: [
                          for (final date in dates)
                            (date.title, Color(date.color), false),
                          for (final plan in plans)
                            (
                              '${plan.time} ${plan.title}'.trim(),
                              AppColors.accent,
                              plan.done,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Semantics(
              button: true,
              expanded: isOpen,
              label: count == 1 ? '$name, 1 entry' : '$name, $count entries',
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              onPressed: onAdd,
              tooltip: 'Add a plan on $name',
              iconSize: 20,
              icon: const Icon(Icons.add),
            ),
          ),
        ],
      ),
    );
  }
}

/// As many lines as fit: text, colour of the dot, and whether it is done.
class _Lines extends StatelessWidget {
  const _Lines({required this.lines, required this.fontSize});

  final List<(String, Color, bool)> lines;
  final double fontSize;

  static const _lineHeight = 1.5;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final style = AppText.small.copyWith(
        fontSize: fontSize,
        height: _lineHeight,
        color: AppColors.textSoft,
      );
      final height =
          MediaQuery.textScalerOf(context).scale(fontSize) * _lineHeight;
      // The one pixel makes up for rounded text heights.
      final room = math.max(0, box.maxHeight ~/ (height + 1));
      final shown = lines.length <= room
          ? lines.length
          : math.max(0, room - 1); // the last line says how many are left
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          for (final (text, color, done) in lines.take(shown))
            Row(
              spacing: 6,
              children: [
                CircleAvatar(radius: 3, backgroundColor: color),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: done
                        ? style.copyWith(
                            color: AppColors.textFaint,
                            decoration: TextDecoration.lineThrough,
                          )
                        : style,
                  ),
                ),
              ],
            ),
          if (shown < lines.length && room > 0)
            Text(
              shown == 0
                  ? '${lines.length} entries'
                  : '+${lines.length - shown} more',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(color: AppColors.accentLight),
            ),
        ],
      );
    },
  );
}
