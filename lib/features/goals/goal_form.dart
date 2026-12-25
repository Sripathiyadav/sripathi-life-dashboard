import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/form_widgets.dart';

typedef AddGoal = void Function({
  required String title,
  required String target,
  required String unit,
  required String why,
});

/// The form for a new goal.
class GoalForm extends StatefulWidget {
  const GoalForm({super.key, required this.onAdd, required this.onCancel});

  final AddGoal onAdd;
  final VoidCallback onCancel;

  @override
  State<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<GoalForm> {
  var _title = '';
  var _target = '1';
  var _unit = '';
  var _why = '';

  void _add() =>
      widget.onAdd(title: _title, target: _target, unit: _unit, why: _why);

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Labelled(
          label: 'Goal',
          child: AppTextField(
            name: 'Goal',
            initialValue: _title,
            hint: 'e.g. Work out 100 times',
            autofocus: true,
            onChanged: (text) => _title = text,
            onSubmitted: _add,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              child: Labelled(
                label: 'Target number',
                child: AppTextField(
                  name: 'Target number',
                  initialValue: _target,
                  numbersOnly: true,
                  onChanged: (text) => _target = text,
                  onSubmitted: _add,
                ),
              ),
            ),
            Expanded(
              child: Labelled(
                label: 'Counted in',
                child: AppTextField(
                  name: 'Counted in',
                  initialValue: _unit,
                  hint: 'workouts',
                  onChanged: (text) => _unit = text,
                  onSubmitted: _add,
                ),
              ),
            ),
          ],
        ),
        Labelled(
          label: 'Why it matters (optional)',
          child: AppTextField(
            name: 'Why it matters',
            initialValue: _why,
            onChanged: (text) => _why = text,
            onSubmitted: _add,
          ),
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _add,
                child: const Text('Add goal'),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: widget.onCancel,
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
