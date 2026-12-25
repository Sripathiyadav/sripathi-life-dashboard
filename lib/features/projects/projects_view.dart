import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/models/project.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/project_rules.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/info_widgets.dart';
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
    return AppPage(
      title: 'Project Board',
      subtitle: 'All ${state.projects.length} streams — no hiding from reality',
      fillsWidth: true,
      firstColumn: [
        WidgetGrid([
          for (final project in state.projects)
            Spot.medium(
              _ProjectWidget(
                project: project,
                stale: state.isStale(project),
                urgent: state.isUrgent(project),
                daysLeft: state.daysLeft(project),
                onTap: () => _open(context, project),
              ),
            ),
          if (state.earlier.isNotEmpty)
            Spot.medium(_EarlierWidget(state.earlier)),
        ]),
        const NotionLink(
          url: NotionLinks.projects,
          label: 'Open Project Board in Notion',
        ),
      ],
    );
  }

  void _open(BuildContext context, Project opened) =>
      openSheet(context, (_, ref) {
        final state = ref.watch(projectsViewModelProvider);
        final project = state.projects.firstWhere(
          (project) => project.info.id == opened.info.id,
        );
        return SheetContent(
          title: '${project.info.icon} ${project.name}',
          child: ProjectDetails(
            project: project,
            today: state.today,
            viewModel: ref.read(projectsViewModelProvider.notifier),
          ),
        );
      });
}

class _ProjectWidget extends StatelessWidget {
  const _ProjectWidget({
    required this.project,
    required this.stale,
    required this.urgent,
    required this.daysLeft,
    required this.onTap,
  });

  final Project project;
  final bool stale;
  final bool urgent;
  final int? daysLeft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final daysLeft = this.daysLeft;
    final next = project.progress.nextAction;
    return ItemWidget(
      onTap: onTap,
      faded: project.status.isParked,
      tint: stale
          ? AppColors.red.withValues(alpha: 0.14)
          : urgent
          ? AppColors.amber.withValues(alpha: 0.14)
          : null,
      leading: ProgressRing(
        percent: project.percent,
        color: Color(project.info.color),
      ),
      title: '${project.info.icon} ${project.name}',
      lines: [
        (project.status.label, Color(project.status.color)),
        if (daysLeft != null)
          (deadlineLabel(daysLeft), urgent ? AppColors.redLight : null),
        if (stale)
          ("No update in $staleAfterDays+ days", AppColors.redLight)
        else
          (next.isEmpty ? project.info.weeklyTarget : 'Next: $next', null),
      ],
    );
  }
}

/// What you wrote about projects that left the board. Only to read.
class _EarlierWidget extends StatelessWidget {
  const _EarlierWidget(this.projects);

  final List<Project> projects;

  @override
  Widget build(BuildContext context) => HomeWidget(
    title: 'Earlier projects',
    onTap: () => openSheet(
      context,
      (_, _) => SheetContent(title: 'Earlier projects', child: _all()),
    ),
    child: FitRows(
      rows: [
        for (final project in projects)
          GlanceRow(
            '${project.info.icon} ${project.name}',
            end: '${project.percent}%',
          ),
      ],
    ),
  );

  Widget _all() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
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
  );
}
