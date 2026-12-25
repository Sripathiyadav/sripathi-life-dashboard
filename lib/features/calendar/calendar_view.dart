import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import 'calendar_view_model.dart';
import 'plan_form.dart';

/// One week with your plans, the exams and the project deadlines.
class CalendarView extends ConsumerWidget {
  const CalendarView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarViewModelProvider);
    final viewModel = ref.read(calendarViewModelProvider.notifier);

    return AppPage(
      title: 'Week',
      subtitle: 'Your plans, exams and deadlines',
      firstColumn: [
        Row(
          children: [
            IconButton.filledTonal(
              onPressed: viewModel.showPreviousWeek,
              tooltip: 'Previous week',
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: TextButton(
                onPressed: viewModel.showThisWeek,
                child: Text.rich(
                  TextSpan(
                    text: state.weekText,
                    style: AppText.body.copyWith(color: AppColors.textSoft),
                    children: [
                      if (!state.isThisWeek)
                        TextSpan(
                          text: '  back to today',
                          style: AppText.small.copyWith(
                            color: AppColors.accentLight,
                          ),
                        ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            IconButton.filledTonal(
              onPressed: viewModel.showNextWeek,
              tooltip: 'Next week',
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        for (final day in state.days.take(4))
          _DayCard(state: state, viewModel: viewModel, day: day),
      ],
      secondColumn: [
        for (final day in state.days.skip(4))
          _DayCard(state: state, viewModel: viewModel, day: day),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.state,
    required this.viewModel,
    required this.day,
  });

  final CalendarState state;
  final CalendarViewModel viewModel;
  final String day;

  @override
  Widget build(BuildContext context) {
    final isToday = day == state.today;
    final name = '${weekdayNames[weekdayOf(day)]} ${dayOfMonth(day)}';
    final editing = state.editing;
    return AppCard(
      lineColor: isToday ? AppColors.accent : AppColors.cardLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isToday ? '$name · today' : name,
                  style: AppText.small.copyWith(
                    fontWeight: FontWeight.w500,
                    color: isToday
                        ? AppColors.accentLight
                        : AppColors.textMuted,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => viewModel.openForm(day),
                tooltip: 'Add a plan on $name',
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          for (final date in state.fixedDatesOn(day)) _FixedDateRow(date),
          for (final plan in state.plansOn(day))
            _PlanRow(
              plan: plan,
              onTap: () => viewModel.openForm(day, plan),
              onToggleDone: () => viewModel.toggleDone(plan),
            ),
          if (state.formDay == day)
            PlanForm(
              // A new key gives every plan its own fresh form.
              key: ValueKey(editing?.id ?? day),
              plan: editing,
              day: day,
              onSave: viewModel.savePlan,
              onCancel: viewModel.closeForm,
              onDelete: editing == null ? null : viewModel.deletePlan,
            ),
        ],
      ),
    );
  }
}

class _FixedDateRow extends StatelessWidget {
  const _FixedDateRow(this.date);

  final FixedDate date;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: Color(date.color).withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(AppRadius.box),
    ),
    child: Text(
      date.title,
      style: AppText.small.copyWith(
        color: Color(date.color),
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.plan,
    required this.onTap,
    required this.onToggleDone,
  });

  final PlanEvent plan;
  final VoidCallback onTap;
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.accent.withValues(alpha: 0.11),
    borderRadius: BorderRadius.circular(AppRadius.box),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Row(
          spacing: 8,
          children: [
            if (plan.time.isNotEmpty)
              Text(
                plan.time,
                style: AppText.small.copyWith(color: AppColors.accentLight),
              ),
            Expanded(
              child: Text(
                plan.title,
                style: AppText.small.copyWith(
                  color: plan.done ? null : AppColors.textSoft,
                  decoration: plan.done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            if (plan.repeat.isNotEmpty)
              const Padding(
                padding: EdgeInsets.all(13),
                child: Icon(
                  Icons.repeat,
                  size: 14,
                  color: AppColors.textMuted,
                  semanticLabel: 'Repeats weekly',
                ),
              )
            else
              IconButton(
                onPressed: onToggleDone,
                tooltip: plan.done
                    ? 'Open ${plan.title} again'
                    : 'Mark ${plan.title} as done',
                iconSize: 18,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  plan.done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: plan.done ? AppColors.greenLight : AppColors.textMuted,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
