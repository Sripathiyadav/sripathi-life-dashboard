import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/models/weekly_review.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import 'question_card.dart';
import 'review_summary.dart';
import 'weekly_view_model.dart';

/// The Sunday review: one question at a time, then a summary.
class WeeklyView extends ConsumerWidget {
  const WeeklyView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(weeklyViewModelProvider);
    final viewModel = ref.read(weeklyViewModelProvider.notifier);
    final question = state.question;

    return AppPage(
      title: 'Weekly Review',
      subtitle: 'Every Sunday · 20 min · Non-negotiable',
      firstColumn: [
        AppCard(
          barColor: AppColors.accent,
          child: Text(
            '"Rahu rewards movement. Saturn rewards discipline. Mercury '
            'rewards visibility. Pick the one most relevant to this week."',
            style: AppText.small.copyWith(
              color: AppColors.textMuted,
              height: 1.6,
            ),
          ),
        ),
        _XpCard(xp: state.xp, grade: state.grade),
        if (state.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (question == null)
          ReviewSummary(state: state, onChange: viewModel.startAgain)
        else
          QuestionCard(state: state, viewModel: viewModel, question: question),
        const NotionLink(
          url: NotionLinks.weekly,
          label: 'Open Weekly Review in Notion',
        ),
      ],
      secondColumn: [
        if (state.pastReviews.isNotEmpty) const SmallLabel('Past reviews'),
        for (final past in state.pastReviews) _PastReviewCard(past),
      ],
    );
  }
}

class _XpCard extends StatelessWidget {
  const _XpCard({required this.xp, required this.grade});

  final int xp;
  final String grade;

  /// The XP that fills the bar.
  static const _fullWeek = 800;

  static const _gradeColors = {
    'S': AppColors.accentLight,
    'A': AppColors.greenLight,
    'B': AppColors.amberLight,
    'C': AppColors.redLight,
  };

  @override
  Widget build(BuildContext context) => AppCard(
    label: 'XP earned this week (auto-calculated)',
    child: Row(
      spacing: 16,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              Text(
                '$xp',
                style: AppText.number.copyWith(
                  fontSize: 36,
                  color: AppColors.accentLight,
                ),
              ),
              const Text(
                'tracked from habit checkoffs · target 400+',
                style: AppText.small,
              ),
              ProgressBar(
                percent: percentOf(xp, _fullWeek),
                color: AppColors.accent,
              ),
            ],
          ),
        ),
        Column(
          children: [
            Text(
              grade,
              style: AppText.number.copyWith(
                fontSize: 46,
                fontWeight: FontWeight.w700,
                color: _gradeColors[grade] ?? AppColors.textFaint,
              ),
            ),
            const Text('grade', style: AppText.small),
          ],
        ),
      ],
    ),
  );
}

class _PastReviewCard extends StatelessWidget {
  const _PastReviewCard(this.review);

  final WeeklyReview review;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text(
                'Week of ${review.weekKey}',
                style: AppText.body.copyWith(color: AppColors.textSoft),
              ),
            ),
            if (review.badge.isNotEmpty)
              Text(review.badge, style: AppText.small),
            Text(
              '${review.xpEarned} XP',
              style: AppText.small.copyWith(color: AppColors.accentLight),
            ),
          ],
        ),
        if (review.nextWeekPriority.isNotEmpty)
          Text(
            'Next: ${review.nextWeekPriority}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.small,
          ),
      ],
    ),
  );
}
