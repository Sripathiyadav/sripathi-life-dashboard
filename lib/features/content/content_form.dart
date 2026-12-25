import 'package:flutter/material.dart';

import '../../domain/catalogue/content_plan.dart';
import '../../domain/models/content_item.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/form_widgets.dart';

typedef AddContent = void Function({
  required String title,
  required String pillar,
  required String format,
  required String platform,
  required ContentStatus status,
});

/// The form for a new piece of content.
class ContentForm extends StatefulWidget {
  const ContentForm({super.key, required this.onAdd, required this.onCancel});

  final AddContent onAdd;
  final VoidCallback onCancel;

  @override
  State<ContentForm> createState() => _ContentFormState();
}

class _ContentFormState extends State<ContentForm> {
  var _title = '';
  var _pillar = contentPillars.first.id;
  var _format = contentFormats.first;
  var _platform = contentPlatforms.keys.first;
  var _status = ContentStatus.idea;

  void _add() => widget.onAdd(
    title: _title,
    pillar: _pillar,
    format: _format,
    platform: _platform,
    status: _status,
  );

  @override
  Widget build(BuildContext context) => AppCard(
    label: 'New piece',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        AppTextField(
          name: 'Title',
          initialValue: _title,
          hint: 'Title / idea...',
          autofocus: true,
          onChanged: (text) => _title = text,
          onSubmitted: _add,
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: AppDropdown(
                name: 'Pillar',
                value: _pillar,
                options: {for (final p in contentPillars) p.id: p.label},
                onChanged: (value) => setState(() => _pillar = value),
              ),
            ),
            Expanded(
              child: AppDropdown(
                name: 'Format',
                value: _format,
                options: {for (final f in contentFormats) f: f},
                onChanged: (value) => setState(() => _format = value),
              ),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: AppDropdown(
                name: 'Platform',
                value: _platform,
                options: contentPlatforms,
                onChanged: (value) => setState(() => _platform = value),
              ),
            ),
            Expanded(
              child: AppDropdown(
                name: 'Status',
                value: _status,
                options: {for (final s in ContentStatus.values) s: s.label},
                onChanged: (value) => setState(() => _status = value),
              ),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: FilledButton(onPressed: _add, child: const Text('Add')),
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
