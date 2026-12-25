import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/info_widgets.dart';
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
        WidgetGrid([
          Spot.small(
            NumberWidget(
              title: 'XP this week',
              value: '${state.xp}',
              caption: 'counted from your to-dos, target 400+',
              color: AppColors.accentLight,
            ),
          ),
          Spot.small(
            NumberWidget(
              title: 'Grade',
              value: state.grade,
              color: _gradeColors[state.grade] ?? AppColors.textFaint,
            ),
          ),
          const Spot.medium(
            HomeWidget(
              title: '✨ Pick one for this week',
              child: GlanceText(
                '"Rahu rewards movement. Saturn rewards discipline. Mercury '
                'rewards visibility."',
              ),
            ),
          ),
          for (final past in state.pastReviews)
            Spot.medium(
              ItemWidget(
                leading: Text(
                  '${past.xpEarned}\nXP',
                  textAlign: TextAlign.center,
                  style: AppText.strong.copyWith(color: AppColors.accentLight),
                ),
                title: 'Week of ${shortDate(past.weekKey)}',
                lines: [
                  if (past.badge.isNotEmpty) (past.badge, null),
                  if (past.nextWeekPriority.isNotEmpty)
                    ('Next: ${past.nextWeekPriority}', null),
                ],
              ),
            ),
        ]),
      ],
    );
  }

  static const _gradeColors = {
    'S': AppColors.accentLight,
    'A': AppColors.greenLight,
    'B': AppColors.amberLight,
    'C': AppColors.redLight,
  };
}
