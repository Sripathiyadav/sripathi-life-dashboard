import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/money.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/money_rules.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/open_close_header.dart';
import 'money_view_model.dart';
import 'share_details.dart';

/// Everyone you paid for, with what they still owe. Tap a person to see each
/// bill.
class PeopleList extends StatelessWidget {
  const PeopleList({super.key, required this.state, required this.viewModel});

  final MoneyState state;
  final MoneyViewModel viewModel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      if (state.people.isEmpty)
        const Text(
          'When you pay for others, choose "I paid for a group" while adding '
          'the money. Then you see here who still owes you what.',
          style: AppText.small,
        ),
      for (final person in state.people) ...[
        OpenCloseHeader(
          isOpen: state.isOpen(person),
          onTap: () => viewModel.togglePerson(person),
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.track,
            child: Text(
              person.name.characters.first.toUpperCase(),
              style: AppText.strong,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(person.name, style: AppText.strong),
              Text(
                person.isSettled
                    ? 'paid everything back'
                    : 'owes ${euros(person.left)} from ${person.openCount} '
                          '${person.openCount == 1 ? 'bill' : 'bills'}',
                style: AppText.small.copyWith(
                  color: person.isSettled
                      ? AppColors.greenLight
                      : AppColors.amberLight,
                ),
              ),
            ],
          ),
        ),
        if (state.isOpen(person)) ...[
          for (final (entry, share) in person.shares)
            ShareDetails(
              key: ValueKey(share.id),
              title: '${entryName(entry)} · ${shortDate(entry.date)}',
              share: share,
              viewModel: viewModel,
            ),
          if (person.openCount > 1)
            FilledButton(
              onPressed: () => viewModel.settle(person),
              child: Text('${person.name} paid all ${euros(person.left)} back'),
            ),
        ],
      ],
    ],
  );
}

/// All entries of the month. Tap one to see its details.
class EntryList extends StatelessWidget {
  const EntryList({super.key, required this.state, required this.viewModel});

  final MoneyState state;
  final MoneyViewModel viewModel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      if (state.summary.entries.isEmpty)
        const Text('Nothing in this month yet.', style: AppText.small),
      for (final entry in state.summary.entries) ...[
        _EntryHeader(
          state: state,
          entry: entry,
          onTap: () => viewModel.toggleEntry(entry),
        ),
        if (state.openEntryId == entry.id) ...[
          for (final share in sharesOf(state.money, entry))
            ShareDetails(
              key: ValueKey(share.id),
              title: share.person,
              share: share,
              viewModel: viewModel,
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () async {
                final name = '${entryName(entry)} ${euros(entry.amount)}';
                if (await confirmDelete(context, 'Delete $name?')) {
                  viewModel.deleteEntry(entry);
                }
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.redLight),
              child: const Text('Delete'),
            ),
          ),
        ],
      ],
    ],
  );
}

class _EntryHeader extends StatelessWidget {
  const _EntryHeader({
    required this.state,
    required this.entry,
    required this.onTap,
  });

  final MoneyState state;
  final MoneyEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final category = categoryOf(entry);
    final shares = sharesOf(state.money, entry);
    return OpenCloseHeader(
      isOpen: state.openEntryId == entry.id,
      onTap: onTap,
      leading: Text(
        category.label.split(' ').first,
        style: const TextStyle(fontSize: 18),
      ),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entryName(entry), style: AppText.body),
                Text(
                  [
                    shortDate(entry.date),
                    if (entry.note.isNotEmpty) entry.note,
                    if (shares.isNotEmpty)
                      'your part ${euros(ownPartOf(state.money, entry))}, '
                          'with ${shares.map((s) => s.person).join(', ')}',
                  ].join(' · '),
                  style: AppText.small,
                ),
              ],
            ),
          ),
          Text(
            signedAmount(entry),
            style: AppText.body.copyWith(
              color: category.isIncome ? AppColors.greenLight : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// The place, or the kind of money when there is none.
String entryName(MoneyEntry entry) {
  final label = categoryOf(entry).label;
  return entry.place.isNotEmpty
      ? entry.place
      : label.substring(label.indexOf(' ') + 1);
}

String signedAmount(MoneyEntry entry) =>
    '${categoryOf(entry).isIncome ? '+' : '−'}${euros(entry.amount)}';
