import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/project.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/info_widgets.dart';
import 'projects_view_model.dart';

/// The open part of a project card. Every change is saved at once.
class ProjectDetails extends StatelessWidget {
  const ProjectDetails({
    super.key,
    required this.project,
    required this.today,
    required this.viewModel,
  });

  final Project project;
  final String today;
  final ProjectsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final info = project.info;
    final color = Color(info.color);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const Divider(color: AppColors.track),
        Labelled(
          label: 'Name',
          child: AppTextField(
            name: 'Name',
            initialValue: project.name,
            hint: info.label,
            onChanged: (text) => viewModel.setName(project, text),
          ),
        ),
        Labelled(
          label: 'Progress %',
          child: Row(
            children: [
              Expanded(
                child: Slider(
                  value: project.percent.clamp(0, 100).toDouble(),
                  max: 100,
                  divisions: 100,
                  activeColor: color,
                  semanticFormatterCallback: (value) => '${value.round()}%',
                  onChanged: (value) =>
                      viewModel.setPercent(project, value.round()),
                ),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '${project.percent}%',
                  textAlign: TextAlign.end,
                  style: AppText.body.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
        Labelled(
          label: 'Status',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final status in ProjectStatus.values)
                ChoicePill(
                  text: status.label,
                  color: Color(status.color),
                  selected: status == project.status,
                  onTap: () => viewModel.setStatus(project, status),
                ),
            ],
          ),
        ),
        Labelled(
          label: 'Deadline',
          child: DateField(
            name: 'Deadline',
            value: project.deadline,
            today: today,
            onChanged: (date) => viewModel.setDeadline(project, date),
          ),
        ),
        Labelled(
          label: 'Weekly target',
          child: Text(
            info.weeklyTarget,
            style: AppText.small.copyWith(color: AppColors.textSoft),
          ),
        ),
        Labelled(
          label: 'Next action',
          child: AppTextField(
            name: 'Next action',
            initialValue: project.progress.nextAction,
            hint: 'One concrete next step...',
            onChanged: (text) => viewModel.setNextAction(project, text),
          ),
        ),
        Labelled(
          label: 'Notes',
          child: AppTextField(
            name: 'Notes',
            initialValue: project.progress.notes,
            hint: "What's blocking you?",
            maxLines: 3,
            onChanged: (text) => viewModel.setNotes(project, text),
          ),
        ),
        AstroNote(info.note),
      ],
    );
  }
}
