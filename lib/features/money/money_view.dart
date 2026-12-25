import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/money_categories.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/money_rules.dart';
import '../../domain/rules/review_rules.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/home_widget.dart';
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
    void add({required bool isIncome}) => openSheet(
      context,
      (context, _) => SheetContent(
        title: isIncome ? 'Money you earned' : 'Money you spent',
        child: EntryForm(
          isIncome: isIncome,
          today: state.today,
          recentPlaces: state.recentPlaces,
          knownPeople: [for (final person in state.people) person.name],
          onAdd: viewModel.addEntry,
          onAdded: () => Navigator.pop(context),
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
    void openSpending() =>
        open('Where it went in $month', (state) => _SpendingDetails(state));

    return AppPage(
      title: 'Money',
      subtitle: 'Income · spending · loan',
      fillsWidth: true,
      firstColumn: [
        MonthSwitch(
          text: month,
          onPrevious: viewModel.showPreviousMonth,
          onNext: viewModel.showNextMonth,
        ),
        WidgetGrid([
          Spot.medium(
            _AddWidget(
              onSpent: () => add(isIncome: false),
              onEarned: () => add(isIncome: true),
            ),
          ),
          Spot.small(
            NumberWidget(
              title: 'Spent',
              value: euros(summary.spending),
              caption: 'your part, without what others owe',
              color: AppColors.amberLight,
              onTap: openEntries,
            ),
          ),
          Spot.small(
            NumberWidget(
              title: 'Owed to you',
              value: euros(state.owedToYou),
              caption: _owedText(state),
              color: AppColors.accentLight,
              onTap: openPeople,
            ),
          ),
          Spot.small(
            NumberWidget(
              title: 'Earned',
              value: euros(summary.income),
              color: AppColors.greenLight,
              onTap: openEntries,
            ),
          ),
          Spot.small(
            NumberWidget(
              title: 'Left',
              value: euros(summary.left),
              caption: 'earned minus spent',
              color: summary.left < 0 ? AppColors.redLight : AppColors.text,
              onTap: openEntries,
            ),
          ),
          Spot.large(
            _SpendingWidget(
              state: state,
              onSwitch: () => viewModel.showByPlace(!state.byPlace),
              onTap: openSpending,
            ),
          ),
          Spot.large(_PeopleWidget(state: state, onTap: openPeople)),
          Spot.large(_EntriesWidget(state: state, onTap: openEntries)),
          Spot.medium(
            _LoanWidget(state: state, onTap: () => openLoan(context)),
          ),
          Spot.small(
            NumberWidget(
              title: '🏠 Rent',
              value: state.money.rent == 0 ? '–' : euros(state.money.rent),
              caption: state.canAddRent
                  ? 'not in $month yet'
                  : summary.hasRent
                  ? '✅ in $month'
                  : 'tap to type it once',
              onTap: () => openRent(context),
            ),
          ),
          if (state.history.isNotEmpty)
            Spot.medium(
              _HistoryWidget(
                history: state.history,
                onTap: () => open(
                  'Month by month',
                  (state) => _HistoryDetails(state.history),
                ),
              ),
            ),
        ]),
      ],
    );
  }

  static String _owedText(MoneyState state) {
    final count = state.people.where((person) => !person.isSettled).length;
    return switch (count) {
      0 => 'nobody owes you',
      1 => 'by 1 person',
      _ => 'by $count people',
    };
  }
}

class _AddWidget extends StatelessWidget {
  const _AddWidget({required this.onSpent, required this.onEarned});

  final VoidCallback onSpent;
  final VoidCallback onEarned;

  @override
  Widget build(BuildContext context) => HomeWidget(
    title: 'Add money',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 10,
      children: [
        const Expanded(
          child: GlanceText('Where you spent it, or who you paid for.'),
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: FilledButton(
                onPressed: onSpent,
                child: const Text('− Spent'),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: onEarned,
                child: const Text('+ Earned'),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// The parts of the month's spending: name, colour, amount.
List<(String, Color, num)> _partsOf(MoneyState state) => state.byPlace
    ? [
        for (final (place, amount) in state.summary.spendingByPlace)
          (place.isEmpty ? 'No place typed' : place, AppColors.accent, amount),
      ]
    : [
        for (final (category, amount) in state.summary.spendingByCategory)
          (category.label, Color(category.color), amount),
      ];

class _SpendingWidget extends StatelessWidget {
  const _SpendingWidget({
    required this.state,
    required this.onSwitch,
    required this.onTap,
  });

  final MoneyState state;
  final VoidCallback onSwitch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final parts = _partsOf(state);
    return HomeWidget(
      title: '📊 Where it went',
      trailing: ChoicePill(
        text: state.byPlace ? 'By place' : 'By kind',
        selected: false,
        onTap: onSwitch,
      ),
      onTap: onTap,
      child: parts.isEmpty
          ? const GlanceText(
              'Add what you spend and where. The biggest part shows up here '
              'first.',
            )
          : FitRows(
              minHeight: 36,
              maxHeight: 46,
              rows: [
                for (final (name, color, amount) in parts)
                  _PartRow(
                    name: name,
                    color: color,
                    amount: amount,
                    total: state.summary.spending,
                  ),
              ],
            ),
    );
  }
}

class _PartRow extends StatelessWidget {
  const _PartRow({
    required this.name,
    required this.color,
    required this.amount,
    required this.total,
  });

  final String name;
  final Color color;
  final num amount;
  final num total;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      GlanceRow(name, end: '${euros(amount)} · ${percentOf(amount, total)}%'),
      ProgressBar(percent: percentOf(amount, total), color: color),
    ],
  );
}

class _SpendingDetails extends StatelessWidget {
  const _SpendingDetails(this.state);

  final MoneyState state;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      if (state.summary.spending == 0)
        const Text('Nothing spent in this month yet.', style: AppText.small),
      for (final (name, color, amount) in _partsOf(state))
        _PartRow(
          name: name,
          color: color,
          amount: amount,
          total: state.summary.spending,
        ),
    ],
  );
}

class _PeopleWidget extends StatelessWidget {
  const _PeopleWidget({required this.state, required this.onTap});

  final MoneyState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => HomeWidget(
    title: '🤝 Who owes you',
    onTap: onTap,
    child: state.people.isEmpty
        ? const GlanceText(
            'Paid for a group? Tap "Spent" and then "I paid for a group". Each '
            'person shows up here with what they still owe.',
          )
        : FitRows(
            rows: [
              for (final person in state.people)
                GlanceRow(
                  person.name,
                  dot: person.isSettled ? AppColors.green : AppColors.amber,
                  end: person.isSettled ? 'paid back' : euros(person.left),
                  endColor: person.isSettled
                      ? AppColors.greenLight
                      : AppColors.amberLight,
                ),
            ],
          ),
  );
}

class _EntriesWidget extends StatelessWidget {
  const _EntriesWidget({required this.state, required this.onTap});

  final MoneyState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final entries = state.summary.entries;
    return HomeWidget(
      title: 'Latest',
      onTap: onTap,
      child: entries.isEmpty
          ? const GlanceText('Nothing in this month yet.')
          : FitRows(
              rows: [
                for (final entry in entries)
                  GlanceRow(
                    '${shortDate(entry.date)} · ${entryName(entry)}',
                    dot: Color(categoryOf(entry).color),
                    end: signedAmount(entry),
                    endColor: categoryOf(entry).isIncome
                        ? AppColors.greenLight
                        : AppColors.textSoft,
                  ),
              ],
            ),
    );
  }
}

class _LoanWidget extends StatelessWidget {
  const _LoanWidget({required this.state, required this.onTap});

  final MoneyState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final loan = state.loan;
    final days = state.daysToRepayment;
    final percent = percentOf(loan.paid, loan.total);
    return ItemWidget(
      onTap: onTap,
      leading: ProgressRing(
        percent: loan.total == 0 ? 0 : percent,
        color: AppColors.green,
      ),
      title: loan.total == 0 ? '🏦 Loan' : '🏦 ${rupees(loan.left)} left',
      lines: [
        if (loan.total == 0)
          ('Tap to type the amount once.', null)
        else
          ('${rupees(loan.paid)} of ${rupees(loan.total)} paid back', null),
        if (days != null)
          (
            days > 0
                ? 'Repayment starts in $days days'
                : 'Repayment started ${fullDate(loan.repaymentStart)}',
            AppColors.amberLight,
          ),
      ],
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
            '✅ In the list of ${monthName(state.month)}',
            style: AppText.small.copyWith(color: AppColors.greenLight),
          ),
      ],
    );
  }
}

class _HistoryWidget extends StatelessWidget {
  const _HistoryWidget({required this.history, required this.onTap});

  final List<MonthSummary> history;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => HomeWidget(
    title: '📅 Month by month',
    onTap: onTap,
    child: FitRows(
      rows: [
        for (final month in history)
          GlanceRow(
            monthName(month.month),
            end: '${euros(month.left)} left',
            dot: month.left < 0 ? AppColors.red : AppColors.green,
          ),
      ],
    ),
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
              ProgressBar(
                percent: percentOf(month.income, largest),
                color: AppColors.green,
              ),
              SpacedText('Spent', euros(month.spending)),
              ProgressBar(
                percent: percentOf(month.spending, largest),
                color: AppColors.amber,
              ),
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
