import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/list_widgets.dart';
import 'journal_field.dart';
import 'journal_view_model.dart';

/// One entry per day, and the days before.
class JournalView extends ConsumerWidget {
  const JournalView({super.key});

  static const _questions = [
    'What went well?',
    'What was hard?',
    'What did I learn?',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(journalViewModelProvider);
    final viewModel = ref.read(journalViewModelProvider.notifier);
    final text = state.text;
    return AppPage(
      title: 'Journal',
      subtitle: 'A few lines about your day',
      action: StepSwitch(
        text: state.isToday ? 'Today' : shortDate(state.date),
        unit: 'day',
        onPrevious: viewModel.showPreviousDay,
        onNext: state.isToday ? null : viewModel.showNextDay,
        onNow: state.isToday ? null : viewModel.showToday,
      ),
      children: [
        PageColumns([
          PageColumn([
            AppCard(
              title: longDate(state.date),
              end: text.isEmpty ? '' : 'Saved',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpace.m,
                children: [
                  JournalField(
                    key: ValueKey(state.date), // a fresh field for every day
                    text: text,
                    onChanged: viewModel.write,
                    minLines: AppPage.isWide(context) ? 11 : 8,
                    hint: state.isToday
                        ? 'Write about today...'
                        : 'Write about this day...',
                  ),
                  Text('Tap a question to start', style: AppText.small),
                  Wrap(
                    spacing: AppSpace.s,
                    runSpacing: AppSpace.s,
                    children: [
                      for (final question in _questions)
                        OutlinedButton(
                          onPressed: () => viewModel.ask(question),
                          child: Text(question),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ], width: 1.618),
          PageColumn([_Earlier(state: state, viewModel: viewModel)]),
        ]),
      ],
    );
  }
}

class _Earlier extends StatelessWidget {
  const _Earlier({required this.state, required this.viewModel});

  final JournalState state;
  final JournalViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final count = state.earlierCount;
    final entries = state.earlier;
    return AppCard(
      title: 'Earlier days',
      end: '$count ${count == 1 ? 'entry' : 'entries'}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpace.m,
        children: [
          AppTextField(
            name: 'Search your journal',
            initialValue: '',
            hint: 'Search your journal',
            onChanged: viewModel.search,
          ),
          RowList(
            empty: count == 0
                ? 'What you write today is here tomorrow.'
                : 'No day has these words.',
            [
              for (final entry in entries)
                ListRow(
                  yearOf(entry.date) == yearOf(state.data.today)
                      ? longDate(entry.date)
                      : '${longDate(entry.date)} ${yearOf(entry.date)}',
                  sub: entry.firstLine,
                  endIcon: entry.date == state.date
                      ? Icons.edit_outlined
                      : Icons.chevron_right,
                  onTap: () => viewModel.openDay(entry.date),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
