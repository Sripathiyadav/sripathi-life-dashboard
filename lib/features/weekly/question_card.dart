import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/levels.dart';
import '../../domain/catalogue/weekly_review_options.dart';
import '../../domain/models/weekly_review.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/item_icons.dart';
import '../../shared/widgets/progress_widgets.dart';
import 'weekly_view_model.dart';

/// One question of the review, with its answer and the way on.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.state,
    required this.viewModel,
    required this.question,
  });

  final WeeklyState state;
  final WeeklyViewModel viewModel;
  final ReviewQuestion question;

  @override
  Widget build(BuildContext context) {
    final number = question.index + 1;
    final count = ReviewQuestion.values.length;
    return AppCard(
      label: 'Question $number of $count',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          ProgressBar(
            percent: percentOf(number, count),
            color: AppColors.accent,
          ),
          Text(question.text, style: AppText.title),
          // A new key gives every question its own fresh field.
          KeyedSubtree(key: ValueKey(question), child: _answer()),
          Row(
            spacing: 8,
            children: [
              if (question.index > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: viewModel.back,
                    child: const Text('Back'),
                  ),
                ),
              Expanded(
                child: FilledButton(
                  onPressed: viewModel.next,
                  child: Text(_nextText(isLast: number == count)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _nextText({required bool isLast}) {
    if (isLast) return 'Finish review';
    // The numbers are filled in already, so there is nothing to skip.
    final canGoOn =
        question == ReviewQuestion.numbers || question.isAnswered(state.review);
    return canGoOn ? 'Next' : 'Skip';
  }

  Widget _answer() {
    final review = state.review;
    return switch (question) {
      ReviewQuestion.numbers => Column(
        spacing: 12,
        children: [
          const Text(
            'Counted from your habits and the Jobs page. Correct what is not '
            'right.',
            style: AppText.small,
          ),
          for (final target in weeklyTargets)
            _TargetRow(
              target: target,
              typed: state.actualText(target),
              counted: state.countedText(target),
              percent: state.percentFor(target),
              onChanged: (text) => viewModel.setActual(target, text),
            ),
        ],
      ),
      ReviewQuestion.whatWorked => AppTextField(
        name: question.text,
        initialValue: review.whatWorked,
        hint: "Be specific. Not 'I was productive' — WHAT exactly worked?",
        maxLines: 4,
        autofocus: true,
        onChanged: viewModel.setWhatWorked,
      ),
      ReviewQuestion.whatBroke => AppTextField(
        name: question.text,
        initialValue: review.whatBroke,
        hint:
            'Pattern recognition, not self-judgment. What specifically '
            'failed?',
        maxLines: 4,
        autofocus: true,
        onChanged: viewModel.setWhatBroke,
      ),
      ReviewQuestion.priority => AppTextField(
        name: question.text,
        initialValue: review.nextWeekPriority,
        hint: 'If everything else collapses, this happens...',
        autofocus: true,
        onChanged: viewModel.setPriority,
        onSubmitted: viewModel.next,
      ),
      ReviewQuestion.theme => _Choices(
        options: weeklyThemes,
        selected: review.theme,
        onSelect: viewModel.setTheme,
      ),
      ReviewQuestion.badge => _Choices(
        options: [for (final l in levels) '${l.emoji} ${l.badge}'],
        selected: review.badge,
        onSelect: viewModel.setBadge,
      ),
    };
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.target,
    required this.typed,
    required this.counted,
    required this.percent,
    required this.onChanged,
  });

  final WeeklyTarget target;
  final String typed;

  /// What the ticked habits add up to.
  final String counted;
  final int percent;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isReached = percent >= 100;
    return Row(
      spacing: 8,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                target.label,
                style: AppText.small.copyWith(color: AppColors.textSoft),
              ),
              if (typed != counted)
                Text('counted: $counted', style: AppText.small),
            ],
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
          child: ProgressBar(
            percent: percent,
            color: isReached ? AppColors.green : AppColors.accent,
          ),
        ),
        SizedBox(
          width: 38,
          child: Text(
            '$percent%',
            textAlign: TextAlign.end,
            style: AppText.small.copyWith(
              color: isReached ? AppColors.greenLight : AppColors.textSoft,
            ),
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
          text: plainText(option),
          selected: option == selected,
          onTap: () => onSelect(option),
        ),
    ],
  );
}
