import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/models/project.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';

/// Everything that is late, in one place: projects past their deadline and
/// plans that were missed.
class LateCard extends StatelessWidget {
  const LateCard({
    super.key,
    required this.projects,
    required this.plans,
    required this.today,
    required this.onOpenProjects,
    required this.onPlanDone,
    required this.onPlanToToday,
  });

  final List<Project> projects;
  final List<PlanEvent> plans;
  final String today;
  final VoidCallback onOpenProjects;
  final ValueChanged<PlanEvent> onPlanDone;
  final ValueChanged<PlanEvent> onPlanToToday;

  @override
  Widget build(BuildContext context) => AppCard(
    barColor: AppColors.red,
    label: 'Late · ${projects.length + plans.length}',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final project in projects)
          _LateRow(
            title: '${project.info.icon} ${project.info.label}',
            late: deadlineLabel(daysBetween(today, project.deadline)),
            actions: [
              TextButton(
                onPressed: onOpenProjects,
                child: const Text('Open projects'),
              ),
            ],
          ),
        for (final plan in plans)
          _LateRow(
            title: '🗓️ ${plan.title}',
            late: 'planned for ${shortDate(plan.date)}',
            actions: [
              TextButton(
                onPressed: () => onPlanDone(plan),
                child: const Text('Done'),
              ),
              TextButton(
                onPressed: () => onPlanToToday(plan),
                child: const Text('Move to today'),
              ),
            ],
          ),
      ],
    ),
  );
}

/// The buttons move below the text when there is no room next to it.
class _LateRow extends StatelessWidget {
  const _LateRow({
    required this.title,
    required this.late,
    required this.actions,
  });

  final String title;
  final String late;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.body.copyWith(color: AppColors.textSoft)),
          Text(late, style: AppText.small.copyWith(color: AppColors.redLight)),
        ],
      ),
      Wrap(children: actions),
    ],
  );
}
