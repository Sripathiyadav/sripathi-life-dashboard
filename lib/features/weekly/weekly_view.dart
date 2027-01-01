import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/item_icons.dart';
import '../../shared/widgets/list_widgets.dart';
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
      title: 'Weekly review',
      subtitle: 'Every Sunday, 20 minutes',
      action: const NotionButton(NotionLinks.weekly),
      children: [
        PageColumns([
          PageColumn([
            if (state.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (question == null)
              ReviewSummary(state: state, onChange: viewModel.startAgain)
            else
              QuestionCard(
                state: state,
                viewModel: viewModel,
                question: question,
              ),
          ], width: 1.618),
          PageColumn([
            StatsCard([
              Stat('XP', '${state.xp}', 'this week, target 400'),
              Stat('Grade', state.grade, 'so far'),
            ]),
            AppCard(
              title: 'Pick one for this week',
              child: Text(
                'Rahu rewards movement. Saturn rewards discipline. Mercury '
                'rewards visibility.',
                style: AppText.body,
              ),
            ),
            AppCard(
              title: 'Past reviews',
              child: RowList(empty: 'Your finished reviews are kept here.', [
                for (final past in state.pastReviews)
                  ListRow(
                    'Week of ${shortDate(past.weekKey)}',
                    sub: [
                      if (past.badge.isNotEmpty) plainText(past.badge),
                      if (past.nextWeekPriority.isNotEmpty)
                        'Next: ${past.nextWeekPriority}',
                    ].join(', '),
                    end: '${past.xpEarned} XP',
                  ),
              ]),
            ),
          ]),
        ]),
      ],
    );
  }
}
