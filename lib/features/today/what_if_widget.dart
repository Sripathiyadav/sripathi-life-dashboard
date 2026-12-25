import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/what_if.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/sheet.dart';
import 'what_if_view_model.dart';

/// A parking place for "what if" thoughts: the open questions and a field for
/// a new one. A tap opens the whole tree.
class WhatIfWidget extends ConsumerWidget {
  const WhatIfWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(whatIfViewModelProvider);
    final viewModel = ref.read(whatIfViewModelProvider.notifier);
    final open = [
      for (final question in state.questions)
        if (!question.settled) question,
    ];
    return HomeWidget(
      title: open.isEmpty ? '🌳 What if...' : '🌳 What if... · ${open.length}',
      onTap: () => openWhatIfs(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Expanded(
            child: open.isEmpty
                ? const GlanceText('Park the worry here and go back to work.')
                : FitRows(
                    minHeight: 20,
                    maxHeight: 24,
                    rows: [
                      for (final question in open.reversed)
                        GlanceRow(question.text, dot: AppColors.green),
                    ],
                  ),
          ),
          QuickAddField(hint: 'What if...', onAdd: viewModel.add),
        ],
      ),
    );
  }
}

void openWhatIfs(BuildContext context) => openSheet(
  context,
  (_, _) => const SheetContent(title: 'What if...', child: _Tree()),
);

/// All questions. Tapping + on one adds another below it, so a thought can
/// branch out like a tree.
class _Tree extends ConsumerWidget {
  const _Tree();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(whatIfViewModelProvider);
    final viewModel = ref.read(whatIfViewModelProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Tap + on a question to let it branch.',
            style: AppText.small,
          ),
        ),
        for (final row in state.rows) ...[
          _QuestionRow(row: row, viewModel: viewModel),
          if (state.addingBelow == row.question.id)
            Padding(
              padding: EdgeInsets.only(left: _indent(row.depth + 1)),
              child: QuickAddField(
                key: ValueKey(row.question.id),
                hint: 'And what if...',
                autofocus: true,
                onAdd: (text) => viewModel.add(text, parentId: row.question.id),
              ),
            ),
        ],
        const SizedBox(height: 4),
        QuickAddField(hint: 'What if...', onAdd: viewModel.add),
      ],
    );
  }
}

/// Deep branches stop moving right, so they still fit on a phone.
double _indent(int depth) => 16.0 * math.min(depth, 6);

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({required this.row, required this.viewModel});

  final WhatIfRow row;
  final WhatIfViewModel viewModel;

  Future<void> _delete(BuildContext context, WhatIf question) async {
    final confirmed =
        row.childCount == 0 ||
        await confirmDelete(
          context,
          'Delete "${question.text}" and everything below it?',
        );
    if (confirmed) viewModel.delete(question);
  }

  @override
  Widget build(BuildContext context) {
    final question = row.question;
    return Container(
      margin: EdgeInsets.only(left: _indent(row.depth)),
      padding: const EdgeInsets.only(left: 4),
      decoration: BoxDecoration(
        color: AppColors.raised,
        borderRadius: BorderRadius.circular(AppRadius.box),
      ),
      child: Row(
        children: [
          if (row.childCount > 0)
            IconButton(
              onPressed: () => viewModel.toggleBranch(question),
              tooltip: row.isClosed ? 'Show the branch' : 'Hide the branch',
              visualDensity: VisualDensity.compact,
              iconSize: 18,
              icon: Icon(
                row.isClosed ? Icons.chevron_right : Icons.expand_more,
              ),
            )
          else
            const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                row.isClosed
                    ? '${question.text} (${row.childCount})'
                    : question.text,
                style: AppText.body.copyWith(
                  color: question.settled ? AppColors.textFaint : null,
                  decoration: question.settled
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () => viewModel.toggleAdding(question),
            tooltip: 'Add a question below',
            visualDensity: VisualDensity.compact,
            iconSize: 20,
            color: AppColors.accentLight,
            icon: const Icon(Icons.add),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'More for this question',
            iconSize: 18,
            iconColor: AppColors.textMuted,
            color: AppColors.menu,
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => viewModel.toggleSettled(question),
                child: Text(question.settled ? 'Open again' : 'Settled'),
              ),
              PopupMenuItem(
                value: () => _delete(context, question),
                child: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
