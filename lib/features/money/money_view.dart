import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/money_categories.dart';
import '../../domain/models/money.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/money_rules.dart';
import '../../domain/rules/review_rules.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'entry_form.dart';
import 'loan_details.dart';
import 'money_view_model.dart';
import 'people_list.dart';

/// The month's money, where it went, who owes you, and the loan.
class MoneyView extends ConsumerWidget {
  const MoneyView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(moneyViewModelProvider);
    final viewModel = ref.read(moneyViewModelProvider.notifier);
    final summary = state.summary;
    final month = monthName(state.month);

    /// Opens a sheet that always shows the latest state.
    void open(String title, Widget Function(MoneyState state) child) =>
        openSheet(
          context,
          (_, ref) => SheetContent(
            title: title,
            child: child(ref.watch(moneyViewModelProvider)),
          ),
        );
    void add() => openSheet(
      context,
      (sheet, _) => SheetContent(
        title: 'Add money',
        child: _AddMoney(
          state: state,
          onAdd: viewModel.addEntry,
          onAdded: () => Navigator.pop(sheet),
        ),
      ),
    );
    void openEntries() => open(
      'All money in $month',
      (state) => EntryList(state: state, viewModel: viewModel),
    );
    void openPeople() => open(
      'Who owes you',
      (state) => PeopleList(state: state, viewModel: viewModel),
    );

    final isWide = AppPage.isWide(context);
    final spending = _SpendingCard(
      state: state,
      onSwitch: () => viewModel.showByPlace(!state.byPlace),
      onMore: () =>
          open('Where it went in $month', (state) => _SpendingDetails(state)),
    );
    final rent = _RentCard(state: state, onAdd: viewModel.addRent);
    final latest = _LatestCard(
      state: state,
      onAdd: add,
      onAll: openEntries,
      onEntry: (entry) => openEntry(context, entry.id),
    );
    final people = _PeopleCard(
      state,
      onTap: (person) => openPerson(context, person.name.toLowerCase()),
    );
    final loan = _LoanCard(state);
    final months = [
      if (state.history.isNotEmpty)
        _HistoryCard(
          history: state.history,
          onTap: () =>
              open('Month by month', (state) => _HistoryDetails(state.history)),
        ),
    ];

    return AppPage(
      title: 'Money',
      subtitle: 'Income, spending and loan',
      action: StepSwitch(
        text: month,
        unit: 'month',
        onPrevious: viewModel.showPreviousMonth,
        onNext: viewModel.showNextMonth,
        onNow: state.isThisMonth ? null : viewModel.showThisMonth,
      ),
      children: [
        StatsCard(columns: isWide ? null : 2, [
          Stat(
            'Spent',
            euros(summary.spending),
            'your part',
            onTap: openEntries,
          ),
          Stat(
            'Left',
            euros(summary.left),
            'earned minus spent',
            onTap: openEntries,
          ),
          Stat(
            'Earned',
            euros(summary.income),
            state.isThisMonth ? 'this month' : 'in $month',
            onTap: openEntries,
          ),
          Stat(
            'Owed to you',
            euros(state.owedToYou),
            _owedText(state),
            onTap: openPeople,
          ),
        ]),
        if (isWide)
          PageColumns([
            PageColumn([spending, rent], grow: 0),
            PageColumn([latest]),
            PageColumn([people, loan, ...months], width: 0.618),
          ])
        else ...[
          spending,
          latest,
          people,
          rent,
          loan,
          ...months,
        ],
      ],
    );
  }

  static String _owedText(MoneyState state) {
    final count = state.people.where((person) => !person.isSettled).length;
    return switch (count) {
      0 => 'by nobody',
      1 => 'by 1 person',
      _ => 'by $count people',
    };
  }
}

/// Spent or earned, and the form for it.
class _AddMoney extends StatefulWidget {
  const _AddMoney({
    required this.state,
    required this.onAdd,
    required this.onAdded,
  });

  final MoneyState state;
  final AddEntry onAdd;
  final VoidCallback onAdded;

  @override
  State<_AddMoney> createState() => _AddMoneyState();
}

class _AddMoneyState extends State<_AddMoney> {
  var _isIncome = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.m,
    children: [
      PillGroup(
        options: const {false: 'Spent', true: 'Earned'},
        selected: _isIncome,
        onSelect: (isIncome) => setState(() => _isIncome = isIncome),
      ),
      EntryForm(
        key: ValueKey(_isIncome), // the kinds of money are different
        isIncome: _isIncome,
        today: widget.state.today,
        recentPlaces: widget.state.recentPlaces,
        knownPeople: [for (final person in widget.state.people) person.name],
        onAdd: widget.onAdd,
        onAdded: widget.onAdded,
      ),
    ],
  );
}

/// The parts of the month's spending.
List<(String, num)> _partsOf(MoneyState state) => state.byPlace
    ? [
        for (final (place, amount) in state.summary.spendingByPlace)
          (place.isEmpty ? 'No place typed' : place, amount),
      ]
    : [
        for (final (category, amount) in state.summary.spendingByCategory)
          (category.label, amount),
      ];

class _SpendingCard extends StatelessWidget {
  const _SpendingCard({
    required this.state,
    required this.onSwitch,
    required this.onMore,
  });

  final MoneyState state;
  final VoidCallback onSwitch;
  final VoidCallback onMore;

  static const _most = 6;

  @override
  Widget build(BuildContext context) {
    final parts = _partsOf(state);
    return AppCard(
      title: 'Where it went',
      trailing: OutlinedButton(
        onPressed: onSwitch,
        child: Text(state.byPlace ? 'By place' : 'By kind'),
      ),
      child: parts.isEmpty
          ? const EmptyText(
              'Add what you spend and where. The biggest part shows up here '
              'first.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpace.l,
              children: [
                for (final (name, amount) in parts.take(_most))
                  _PartLine(
                    name: name,
                    amount: amount,
                    total: state.summary.spending,
                  ),
                if (parts.length > _most)
                  ListRow(
                    '${parts.length - _most} more',
                    endIcon: Icons.chevron_right,
                    onTap: onMore,
                  ),
              ],
            ),
    );
  }
}

class _PartLine extends StatelessWidget {
  const _PartLine({
    required this.name,
    required this.amount,
    required this.total,
  });

  final String name;
  final num amount;
  final num total;

  @override
  Widget build(BuildContext context) {
    final percent = percentOf(amount, total);
    return ProgressLine(
      name: name,
      percent: percent,
      end: '${euros(amount)}, $percent%',
    );
  }
}

class _SpendingDetails extends StatelessWidget {
  const _SpendingDetails(this.state);

  final MoneyState state;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.l,
    children: [
      if (state.summary.spending == 0)
        Text('Nothing spent in this month yet.', style: AppText.small),
      for (final (name, amount) in _partsOf(state))
        _PartLine(name: name, amount: amount, total: state.summary.spending),
    ],
  );
}

class _PeopleCard extends StatelessWidget {
  const _PeopleCard(this.state, {required this.onTap});

  final MoneyState state;
  final ValueChanged<PersonDebt> onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    title: 'Who owes you',
    child: RowList(
      empty:
          'Paid for a group? Add it and choose "I paid for a group". Each '
          'person shows up here with what they still owe.',
      [
        for (final person in state.people)
          ListRow(
            person.name,
            end: person.isSettled ? 'paid back' : euros(person.left),
            onTap: () => onTap(person),
          ),
      ],
    ),
  );
}

class _LatestCard extends StatelessWidget {
  const _LatestCard({
    required this.state,
    required this.onAdd,
    required this.onAll,
    required this.onEntry,
  });

  final MoneyState state;
  final VoidCallback onAdd;
  final VoidCallback onAll;
  final ValueChanged<MoneyEntry> onEntry;

  static const _most = 6;

  @override
  Widget build(BuildContext context) {
    final entries = state.summary.entries;
    return AppCard(
      title: 'Latest',
      trailing: entries.isEmpty ? null : HeadingLink('See all', onTap: onAll),
      onAdd: onAdd,
      addLabel: 'Add income or spending',
      child: RowList(empty: 'Nothing in this month yet.', [
        for (final entry in entries.take(_most))
          ListRow(
            entryName(entry),
            sub: shortDate(entry.date),
            end: signedAmount(entry),
            endColor: categoryOf(entry).isIncome ? AppColors.text : null,
            onTap: () => onEntry(entry),
          ),
      ]),
    );
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard(this.state);

  final MoneyState state;

  @override
  Widget build(BuildContext context) {
    final loan = state.loan;
    final days = state.daysToRepayment;
    final percent = percentOf(loan.paid, loan.total);
    return AppSurface(
      child: InkWell(
        onTap: () => openLoan(context),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpace.s,
            children: [
              CardHeading('Loan', end: loan.total == 0 ? '' : '$percent%'),
              if (loan.total == 0)
                Text('Tap to type the amount once.', style: AppText.small)
              else ...[
                ProgressBar(percent: percent),
                Text(
                  '${rupees(loan.paid)} of ${rupees(loan.total)} paid back',
                  style: AppText.small,
                ),
              ],
              if (days != null)
                Text(
                  days > 0
                      ? 'Repayment starts in $days days'
                      : 'Repayment started ${fullDate(loan.repaymentStart)}',
                  style: AppText.small,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The rent of every month, and whether it is in the list of this one.
class _RentCard extends StatelessWidget {
  const _RentCard({required this.state, required this.onAdd});

  final MoneyState state;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final rent = state.money.rent;
    final month = monthName(state.month);
    return AppCard(
      title: 'Rent',
      child: ListRow(
        rent == 0 ? 'Not typed yet' : euros(rent),
        sub: rent == 0
            ? 'Tap to type it once'
            : state.summary.hasRent
            ? 'in $month'
            : 'not in $month yet',
        onTap: () => openRent(context),
        trailing: state.canAddRent
            ? OutlinedButton(onPressed: onAdd, child: const Text('Add'))
            : null,
      ),
    );
  }
}

/// The rent is typed once and added to a month with one tap.
class _RentDetails extends StatelessWidget {
  const _RentDetails({required this.state, required this.viewModel});

  final MoneyState state;
  final MoneyViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final rent = state.money.rent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Labelled(
          label: 'Rent per month in $everydayCurrency',
          child: AppTextField(
            name: 'Rent per month',
            initialValue: rent == 0 ? '' : numberText(rent),
            numbersOnly: true,
            onChanged: viewModel.setRent,
          ),
        ),
        if (state.canAddRent)
          FilledButton(
            onPressed: viewModel.addRent,
            child: Text('Add rent to ${monthName(state.month)}'),
          )
        else if (state.summary.hasRent)
          Text(
            'In the list of ${monthName(state.month)}',
            style: AppText.small.copyWith(color: AppColors.text),
          ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.history, required this.onTap});

  final List<MonthSummary> history;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    title: 'Month by month',
    child: RowList([
      for (final month in history)
        ListRow(
          monthName(month.month),
          end: month.left < 0
              ? '${euros(-month.left)} over'
              : '${euros(month.left)} left',
          endColor: month.left < 0 ? AppColors.red : null,
          onTap: onTap,
        ),
    ]),
  );
}

/// Earned and spent, month by month.
class _HistoryDetails extends StatelessWidget {
  const _HistoryDetails(this.months);

  final List<MonthSummary> months;

  @override
  Widget build(BuildContext context) {
    final largest = months
        .expand((month) => [month.income, month.spending])
        .fold<num>(1, (a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        for (final month in months)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              SpacedText(monthName(month.month), '${euros(month.left)} left'),
              SpacedText('Earned', euros(month.income)),
              ProgressBar(percent: percentOf(month.income, largest)),
              SpacedText('Spent', euros(month.spending)),
              ProgressBar(percent: percentOf(month.spending, largest)),
            ],
          ),
      ],
    );
  }
}

void openLoan(BuildContext context) => _openMoney(
  context,
  (_) => 'Loan',
  (state, viewModel) => LoanDetails(state: state, viewModel: viewModel),
);

void openRent(BuildContext context) => _openMoney(
  context,
  (_) => 'Rent',
  (state, viewModel) => _RentDetails(state: state, viewModel: viewModel),
);

/// Shows one entry in the list of its month.
void openEntry(BuildContext context, int id) => _openMoney(
  context,
  (state) => 'All money in ${monthName(state.month)}',
  (state, viewModel) => EntryList(state: state, viewModel: viewModel),
  before: (viewModel) => viewModel.showEntry(id),
);

/// Shows what one person owes you. [name] is in small letters.
void openPerson(BuildContext context, String name) => _openMoney(
  context,
  (_) => 'Who owes you',
  (state, viewModel) => PeopleList(state: state, viewModel: viewModel),
  before: (viewModel) => viewModel.showPerson(name),
);

void _openMoney(
  BuildContext context,
  String Function(MoneyState state) title,
  Widget Function(MoneyState state, MoneyViewModel viewModel) child, {
  void Function(MoneyViewModel viewModel)? before,
}) => openSheetOf(context, moneyViewModelProvider, (ref) {
  final state = ref.watch(moneyViewModelProvider);
  return SheetContent(
    title: title(state),
    child: child(state, ref.read(moneyViewModelProvider.notifier)),
  );
}, before: before ?? (_) {});
