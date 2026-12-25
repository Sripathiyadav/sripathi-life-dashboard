import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/models/project.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/project_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/open_close_header.dart';
import '../../shared/widgets/progress_widgets.dart';
import 'project_details.dart';
import 'projects_view_model.dart';

/// All projects with progress, status and deadline.
class ProjectsView extends ConsumerWidget {
  const ProjectsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(projectsViewModelProvider);
    final viewModel = ref.read(projectsViewModelProvider.notifier);

    final projects = state.projects;
    final half = (projects.length / 2).ceil();
    Widget card(Project project) => _ProjectCard(
      project: project,
      stale: state.isStale(project),
      urgent: state.isUrgent(project),
      daysLeft: state.daysLeft(project),
      isOpen: state.isOpen(project),
      onToggle: () => viewModel.toggleOpen(project),
      details: ProjectDetails(
        project: project,
        today: state.today,
        viewModel: viewModel,
      ),
    );

    return AppPage(
      title: 'Project Board',
      subtitle: 'All ${projects.length} streams — no hiding from reality',
      firstColumn: [for (final project in projects.take(half)) card(project)],
      secondColumn: [
        for (final project in projects.skip(half)) card(project),
        if (state.earlier.isNotEmpty) _EarlierCard(state.earlier),
        const NotionLink(
          url: NotionLinks.projects,
          label: 'Open Project Board in Notion',
        ),
      ],
    );
  }
}

/// What you wrote about projects that left the board. Only to read.
class _EarlierCard extends StatelessWidget {
  const _EarlierCard(this.projects);

  final List<Project> projects;

  @override
  Widget build(BuildContext context) => AppCard(
    label: 'Earlier projects',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final project in projects)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${project.info.icon} ${project.name} · ${project.percent}%',
                style: AppText.body,
              ),
              if (project.progress.nextAction.isNotEmpty)
                Text(
                  'Next: ${project.progress.nextAction}',
                  style: AppText.small,
                ),
              if (project.progress.notes.isNotEmpty)
                Text(project.progress.notes, style: AppText.small),
            ],
          ),
      ],
    ),
  );
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.project,
    required this.stale,
    required this.urgent,
    required this.daysLeft,
    required this.isOpen,
    required this.onToggle,
    required this.details,
  });

  final Project project;
  final bool stale;
  final bool urgent;
  final int? daysLeft;
  final bool isOpen;
  final VoidCallback onToggle;
  final Widget details;

  @override
  Widget build(BuildContext context) {
    final info = project.info;
    final daysLeft = this.daysLeft;
    final lastUpdated = project.progress.lastUpdated;
    return AppCard(
      faded: project.status.isParked,
      lineColor: stale
          ? AppColors.red.withValues(alpha: 0.4)
          : urgent
          ? AppColors.amber.withValues(alpha: 0.4)
          : AppColors.cardLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (stale)
            Text(
              "🔴 Stale — no update in $staleAfterDays+ days. What's the "
              'blocker?',
              style: AppText.small.copyWith(color: AppColors.redLight),
            ),
          OpenCloseHeader(
            isOpen: isOpen,
            onTap: onToggle,
            leading: ProgressRing(
              percent: project.percent,
              color: Color(info.color),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text('${info.icon} ${project.name}', style: AppText.strong),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Pill(
                      project.status.label,
                      color: Color(project.status.color),
                    ),
                    if (daysLeft != null)
                      Text(
                        deadlineLabel(daysLeft),
                        style: AppText.small.copyWith(
                          color: urgent ? AppColors.redLight : null,
                        ),
                      ),
                    if (lastUpdated != null)
                      Text('updated $lastUpdated', style: AppText.small),
                  ],
                ),
              ],
            ),
          ),
          if (isOpen) details,
        ],
      ),
    );
  }
}
