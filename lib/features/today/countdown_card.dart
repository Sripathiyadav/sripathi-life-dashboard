import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/exam.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/exam_rules.dart';
import '../../shared/widgets/app_card.dart';

/// The days until the next exam.
class CountdownCard extends StatelessWidget {
  const CountdownCard({
    super.key,
    required this.exam,
    required this.today,
    required this.onTap,
  });

  final Exam exam;
  final String today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = daysBetween(today, exam.date);
    final hours = hoursPerDayNeeded(exam, today);
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AppCard(
          barColor: AppColors.amber,
          child: Row(
            spacing: 16,
            children: [
              Text(
                days == 0 ? '🎓' : '$days',
                style: AppText.number.copyWith(
                  fontSize: 40,
                  color: AppColors.amberLight,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(switch (days) {
                      0 => '${exam.name} exam is today',
                      1 => 'day to the ${exam.name} exam',
                      _ => 'days to the ${exam.name} exam',
                    }, style: AppText.strong),
                    Text(
                      [
                        fullDate(exam.date),
                        if (hours != null) '${hours}h a day to hit your target',
                      ].join(' · '),
                      style: AppText.small,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
