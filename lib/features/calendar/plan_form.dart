import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/plan_event.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/form_widgets.dart';

typedef SavePlan = void Function({
  required String title,
  required String date,
  required String time,
  required Set<int> repeat,
});

/// The form for a new plan, or for changing [plan].
class PlanForm extends StatefulWidget {
  const PlanForm({
    super.key,
    required this.plan,
    required this.day,
    required this.onSave,
    required this.onCancel,
    required this.onDelete,
  });

  final PlanEvent? plan;

  /// The day a new plan starts with.
  final String day;
  final SavePlan onSave;
  final VoidCallback onCancel;

  /// Null for a new plan.
  final VoidCallback? onDelete;

  @override
  State<PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<PlanForm> {
  late var _title = widget.plan?.title ?? '';
  late var _date = widget.plan?.date ?? widget.day;
  late var _time = widget.plan?.time ?? '';
  late final _repeat = {...?widget.plan?.repeat};

  bool get _canSave => _title.trim().isNotEmpty;

  void _save() =>
      widget.onSave(title: _title, date: _date, time: _time, repeat: _repeat);

  void _toggleRepeat(int weekday) => setState(() {
    if (!_repeat.remove(weekday)) _repeat.add(weekday);
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        AppTextField(
          name: 'Plan',
          initialValue: _title,
          hint: "What's the plan?",
          autofocus: true,
          onChanged: (text) => setState(() => _title = text),
          onSubmitted: _canSave ? _save : null,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              child: Labelled(
                label: 'Day',
                child: DateField(
                  name: 'Day',
                  value: _date,
                  today: widget.day,
                  canClear: false,
                  onChanged: (date) => setState(() => _date = date),
                ),
              ),
            ),
            Expanded(
              child: Labelled(
                label: 'Time (optional)',
                child: TimeField(
                  name: 'Time',
                  value: _time,
                  onChanged: (time) => setState(() => _time = time),
                ),
              ),
            ),
          ],
        ),
        Labelled(
          label: 'Repeat every week on',
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (weekday, name) in weekdayNames.indexed)
                ChoicePill(
                  text: name,
                  selected: _repeat.contains(weekday),
                  onTap: () => _toggleRepeat(weekday),
                ),
            ],
          ),
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _canSave ? _save : null,
                child: const Text('Save'),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: widget.onCancel,
                child: const Text('Cancel'),
              ),
            ),
            if (widget.onDelete != null)
              OutlinedButton(
                onPressed: widget.onDelete,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.redLight,
                ),
                child: const Text('Delete'),
              ),
          ],
        ),
      ],
    ),
  );
}
