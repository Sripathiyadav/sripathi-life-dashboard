import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/form_widgets.dart';

/// The one thing that matters today, at the top of the page.
class MainTaskCard extends StatelessWidget {
  const MainTaskCard({
    super.key,
    required this.task,
    required this.done,
    required this.onChanged,
    required this.onToggle,
  });

  final String task;
  final bool done;
  final ValueChanged<String> onChanged;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => AppCard(
    label: done ? '🎯 Main task · done' : '🎯 One main task today',
    lineColor: done ? AppColors.green : AppColors.accent,
    child: Row(
      spacing: 8,
      children: [
        Expanded(
          child: AppTextField(
            name: 'Main task',
            initialValue: task,
            hint: 'If only one thing gets done today, it is...',
            onChanged: onChanged,
          ),
        ),
        IconButton(
          onPressed: task.isEmpty ? null : onToggle,
          tooltip: done ? 'Open the main task again' : 'Main task done',
          icon: Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 28,
            color: done
                ? AppColors.greenLight
                : task.isEmpty
                ? AppColors.track
                : AppColors.accentLight,
          ),
        ),
      ],
    ),
  );
}
