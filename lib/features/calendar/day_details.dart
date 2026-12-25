import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/plan_event.dart';
import '../../shared/widgets/form_widgets.dart';
import 'calendar_view_model.dart';
import 'plan_form.dart';

/// Everything on one day, to tick off, change and add to.
class DayDetails extends StatelessWidget {
  const DayDetails({
    super.key,
    required this.state,
    required this.viewModel,
    required this.day,
  });

  final CalendarState state;
  final CalendarViewModel viewModel;
  final String day;

  @override
  Widget build(BuildContext context) {
    final dates = state.fixedDatesOn(day);
    final plans = state.plansOn(day);
    final editing = state.editing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (state.canWork(day))
          _WorkChoice(state: state, viewModel: viewModel, day: day),
        if (dates.isEmpty && plans.isEmpty && state.formDay != day)
          const Text('Nothing planned.', style: AppText.small),
        for (final date in dates) _FixedDateRow(date),
        for (final plan in plans)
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
          )
        else
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => viewModel.openForm(day),
              child: const Text('+ Add a plan'),
            ),
          ),
      ],
    );
  }
}

/// Whether you worked on that day. Changes only that day.
class _WorkChoice extends StatelessWidget {
  const _WorkChoice({
    required this.state,
    required this.viewModel,
    required this.day,
  });

  final CalendarState state;
  final CalendarViewModel viewModel;
  final String day;

  @override
  Widget build(BuildContext context) {
    final work = state.workDay(day);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Labelled(
        label: day == state.today ? 'Work today' : 'Work on this day',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoicePill(
              text: 'None',
              selected: work == null,
              onTap: () => viewModel.removeWorkDay(day),
            ),
            ChoicePill(
              text: 'Half, up to 4 h',
              selected: work != null && work.isHalf,
              onTap: () => viewModel.markWorkDay(day, isHalf: true),
            ),
            ChoicePill(
              text: 'Full day',
              selected: work != null && !work.isHalf,
              onTap: () => viewModel.markWorkDay(day, isHalf: false),
            ),
          ],
        ),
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
