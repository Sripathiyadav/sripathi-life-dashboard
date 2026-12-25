import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/weekly_review_options.dart';
import '../../shared/widgets/app_card.dart';
import 'weekly_view_model.dart';

/// This week's finished review.
class ReviewSummary extends StatelessWidget {
  const ReviewSummary({super.key, required this.state, required this.onChange});

  final WeeklyState state;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final review = state.review;
    final answers = {
      'What worked': review.whatWorked,
      'What broke down': review.whatBroke,
      'Priority for next week': review.nextWeekPriority,
      'Theme': review.theme,
      'Badge': review.badge,
    };
    return AppCard(
      lineColor: AppColors.green.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text('✅ Review done. Good work.', style: AppText.title),
          for (final target in weeklyTargets)
            Row(
              children: [
                Expanded(child: Text(target.label, style: AppText.small)),
                Text(
                  '${state.actualText(target)} / ${target.target}',
                  style: AppText.small.copyWith(
                    color: state.percentFor(target) >= 100
                        ? AppColors.greenLight
                        : AppColors.textSoft,
                  ),
                ),
              ],
            ),
          for (final answer in answers.entries)
            if (answer.value.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SmallLabel(answer.key),
                  Text(answer.value, style: AppText.body),
                ],
              ),
          OutlinedButton(
            onPressed: onChange,
            child: const Text('Change answers'),
          ),
        ],
      ),
    );
  }
}
