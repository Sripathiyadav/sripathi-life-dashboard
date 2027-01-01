import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/models/project.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/project_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'project_details.dart';
import 'projects_view_model.dart';

/// All projects with progress, status and deadline.
class ProjectsView extends ConsumerWidget {
  const ProjectsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(projectsViewModelProvider);
    final active = [
      for (final project in state.projects)
        if (!project.status.isParked) project,
    ];
    final parked = [
      for (final project in state.projects)
        if (project.status.isParked) project,
    ];
    final count = active.length;
    return AppPage(
      title: 'Projects',
      subtitle: 'Progress, next step and deadline',
      action: const NotionButton(NotionLinks.projects),
      children: [
        PageColumns([
          PageColumn([
            AppCard(
              title: 'Active',
              end: '$count ${count == 1 ? 'project' : 'projects'}',
              child: active.isEmpty
                  ? const EmptyText('Nothing active. Open one to start again.')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpace.l,
                      children: [
                        for (final project in active)
                          _ProjectLine(
                            project: project,
                            stale: state.isStale(project),
                            urgent: state.isUrgent(project),
                            daysLeft: state.daysLeft(project),
                          ),
                      ],
                    ),
            ),
          ], width: 1.618),
          if (parked.isNotEmpty || state.earlier.isNotEmpty)
            PageColumn([
              if (parked.isNotEmpty)
                AppCard(
                  title: 'Paused and done',
                  child: RowList([
                    for (final project in parked)
                      ListRow(
                        project.name,
                        sub: project.status.label,
                        end: '${project.percent}%',
                        onTap: () => openProject(context, project.info.id),
                      ),
                  ]),
                ),
              if (state.earlier.isNotEmpty) _EarlierCard(state.earlier),
            ]),
        ]),
      ],
    );
  }
}

class _ProjectLine extends StatelessWidget {
  const _ProjectLine({
    required this.project,
    required this.stale,
    required this.urgent,
    required this.daysLeft,
  });

  final Project project;
  final bool stale;
  final bool urgent;
  final int? daysLeft;

  @override
  Widget build(BuildContext context) {
    final daysLeft = this.daysLeft;
    final next = project.progress.nextAction;
    return ProgressLine(
      name: project.name,
      percent: project.percent,
      end: daysLeft == null ? 'No deadline' : deadlineLabel(daysLeft),
      endColor: urgent ? AppColors.red : null,
      sub: next.isEmpty ? project.info.weeklyTarget : 'Next: $next',
      subEnd: stale
          ? 'No update in $staleAfterDays days'
          : project.status.label,
      subEndColor: stale ? AppColors.red : toneColor(project.status.tone),
      onTap: () => openProject(context, project.info.id),
    );
  }
}

/// What you wrote about projects that left the board. Only to read.
class _EarlierCard extends StatelessWidget {
  const _EarlierCard(this.projects);

  final List<Project> projects;

  @override
  Widget build(BuildContext context) => AppCard(
    title: 'Earlier projects',
    child: RowList([
      for (final project in projects)
        ListRow(
          project.name,
          end: '${project.percent}%',
          onTap: () => openSheet(
            context,
            (_, _) =>
                SheetContent(title: project.name, child: _details(project)),
          ),
        ),
    ]),
  );

  Widget _details(Project project) {
    final ProjectProgress(:nextAction, :notes) = project.progress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.m,
      children: [
        ProgressBar(percent: project.percent),
        Text('${project.percent}% done', style: AppText.small),
        if (nextAction.isNotEmpty)
          Labelled(
            label: 'Next action',
            child: Text(nextAction, style: AppText.body),
          ),
        if (notes.isNotEmpty)
          Labelled(
            label: 'Notes',
            child: Text(notes, style: AppText.body),
          ),
      ],
    );
  }
}

/// Shows one project, by the id of its info.
void openProject(BuildContext context, String id) => openSheet(context, (
  _,
  ref,
) {
  final state = ref.watch(projectsViewModelProvider);
  final project = state.projects.firstWhere((project) => project.info.id == id);
  return SheetContent(
    title: project.name,
    child: ProjectDetails(
      project: project,
      today: state.today,
      viewModel: ref.read(projectsViewModelProvider.notifier),
    ),
  );
});
