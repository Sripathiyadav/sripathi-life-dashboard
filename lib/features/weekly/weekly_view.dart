import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/levels.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/catalogue/weekly_review_options.dart';
import '../../domain/models/weekly_review.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import 'weekly_view_model.dart';

/// The Sunday review.
class WeeklyView extends ConsumerWidget {
  const WeeklyView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(weeklyViewModelProvider);
    final viewModel = ref.read(weeklyViewModelProvider.notifier);
    final review = state.review;

    return AppPage(
      title: '🌙 Weekly Review',
      subtitle: 'Every Sunday · 20 min · Non-negotiable',
      children: [
        AppCard(
          barColor: AppColors.purple,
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
        AppCard(
          label: 'Last week honest count',
          child: Column(
            spacing: 12,
            children: [
              for (final target in weeklyTargets)
                _TargetRow(
                  target: target,
                  typed: review.actuals[target.id] ?? '',
                  percent: state.percentFor(target),
                  onChanged: (text) => viewModel.setActual(target, text),
                ),
            ],
          ),
        ),
        AppCard(
          label: 'What actually worked this week?',
          child: AppTextField(
            name: 'What worked',
            initialValue: review.whatWorked,
            hint: "Be specific. Not 'I was productive' — WHAT exactly worked?",
            maxLines: 3,
            onChanged: viewModel.setWhatWorked,
          ),
        ),
        AppCard(
          label: 'What broke down and why?',
          child: AppTextField(
            name: 'What broke down',
            initialValue: review.whatBroke,
            hint:
                'Pattern recognition, not self-judgment. What specifically '
                'failed?',
            maxLines: 3,
            onChanged: viewModel.setWhatBroke,
          ),
        ),
        AppCard(
          label: 'Next week — ONE non-negotiable priority',
          child: AppTextField(
            name: 'Priority for next week',
            initialValue: review.nextWeekPriority,
            hint: 'If everything else collapses, this happens...',
            onChanged: viewModel.setPriority,
          ),
        ),
        AppCard(
          label: "This week's theme",
          child: _Choices(
            options: weeklyThemes,
            selected: review.theme,
            onSelect: viewModel.setTheme,
          ),
        ),
        AppCard(
          label: 'Badge earned',
          child: _Choices(
            options: [for (final l in levels) '${l.emoji} ${l.badge}'],
            selected: review.badge,
            onSelect: viewModel.setBadge,
          ),
        ),
        FilledButton(
          onPressed: viewModel.save,
          child: Text(
            state.justSaved ? '✅ Saved! Good work.' : "Save this week's review",
          ),
        ),
        const NotionLink(
          url: NotionLinks.weekly,
          label: 'Open Weekly Review in Notion',
        ),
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
    'S': AppColors.purpleLight,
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
                  color: AppColors.purpleLight,
                ),
              ),
              const Text(
                'tracked from habit checkoffs · target 400+',
                style: AppText.small,
              ),
              ProgressBar(
                percent: percentOf(xp, _fullWeek),
                color: AppColors.purple,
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

class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.target,
    required this.typed,
    required this.percent,
    required this.onChanged,
  });

  final WeeklyTarget target;
  final String typed;
  final int percent;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final color = percent >= 100
        ? AppColors.greenLight
        : percent >= 60
        ? AppColors.amberLight
        : AppColors.redLight;
    return Row(
      spacing: 8,
      children: [
        Expanded(
          flex: 3,
          child: Text(
            target.label,
            style: AppText.small.copyWith(color: AppColors.textMuted),
          ),
        ),
        SizedBox(
          width: 52,
          child: AppTextField(
            name: target.label,
            initialValue: typed,
            hint: '0',
            numbersOnly: true,
            onChanged: onChanged,
          ),
        ),
        Text('/${target.target}', style: AppText.small),
        Expanded(
          flex: 2,
          child: ProgressBar(percent: percent, color: color),
        ),
        SizedBox(
          width: 38,
          child: Text(
            '$percent%',
            textAlign: TextAlign.end,
            style: AppText.small.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final option in options)
        ChoicePill(
          text: option,
          selected: option == selected,
          onTap: () => onSelect(option),
        ),
    ],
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
              style: AppText.small.copyWith(color: AppColors.purpleLight),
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
