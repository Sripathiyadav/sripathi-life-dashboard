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
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import 'entry_form.dart';
import 'loan_card.dart';
import 'money_view_model.dart';

/// The month's money, where it went, and the loan.
class MoneyView extends ConsumerWidget {
  const MoneyView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(moneyViewModelProvider);
    final viewModel = ref.read(moneyViewModelProvider.notifier);
    final summary = state.summary;

    return AppPage(
      title: 'Money',
      subtitle: 'Income · spending · loan. Only kept in this browser.',
      firstColumn: [
        Row(
          children: [
            IconButton.filledTonal(
              onPressed: viewModel.showPreviousMonth,
              tooltip: 'Previous month',
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                monthName(state.month),
                textAlign: TextAlign.center,
                style: AppText.strong,
              ),
            ),
            IconButton.filledTonal(
              onPressed: viewModel.showNextMonth,
              tooltip: 'Next month',
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        EqualRow(
          children: [
            _TotalCard('earned', summary.income, AppColors.greenLight),
            _TotalCard('spent', summary.spending, AppColors.amberLight),
            _TotalCard(
              'left',
              summary.left,
              summary.left < 0 ? AppColors.redLight : AppColors.accentLight,
            ),
          ],
        ),
        EntryForm(today: state.today, onAdd: viewModel.addEntry),
        _RentCard(state: state, viewModel: viewModel),
        if (summary.entries.isNotEmpty)
          AppCard(
            label: 'All entries',
            child: Column(
              spacing: 8,
              children: [
                for (final entry in summary.entries)
                  _EntryRow(
                    entry: entry,
                    onDelete: () => viewModel.deleteEntry(entry),
                  ),
              ],
            ),
          ),
      ],
      secondColumn: [
        LoanCard(state: state, viewModel: viewModel),
        _SpendingCard(summary),
        if (state.history.isNotEmpty) _HistoryCard(state.history),
      ],
    );
  }
}

/// A total that shrinks instead of breaking into two lines.
class _TotalCard extends StatelessWidget {
  const _TotalCard(this.caption, this.amount, this.color);

  final String caption;
  final num amount;
  final Color color;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      spacing: 4,
      children: [
        FittedBox(
          child: Text(
            euros(amount),
            style: AppText.number.copyWith(color: color),
          ),
        ),
        Text(caption, style: AppText.small),
      ],
    ),
  );
}

/// The rent is typed once and added to a month with one tap.
class _RentCard extends StatelessWidget {
  const _RentCard({required this.state, required this.viewModel});

  final MoneyState state;
  final MoneyViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final rent = state.money.rent;
    return AppCard(
      label: '🏠 Rent per month in $everydayCurrency',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          AppTextField(
            name: 'Rent per month',
            initialValue: rent == 0 ? '' : numberText(rent),
            numbersOnly: true,
            onChanged: viewModel.setRent,
          ),
          if (state.canAddRent)
            OutlinedButton(
              onPressed: viewModel.addRent,
              child: Text('Add rent to ${monthName(state.month)}'),
            )
          else if (state.summary.hasRent)
            Text(
              '✅ In the list of ${monthName(state.month)}',
              style: AppText.small.copyWith(color: AppColors.greenLight),
            ),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.onDelete});

  final MoneyEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final category = categoryOf(entry);
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(category.label, style: AppText.body),
              Text(
                [
                  shortDate(entry.date),
                  if (entry.note.isNotEmpty) entry.note,
                ].join(' · '),
                style: AppText.small,
              ),
            ],
          ),
        ),
        Text(
          '${category.isIncome ? '+' : '−'}${euros(entry.amount)}',
          style: AppText.body.copyWith(
            color: category.isIncome ? AppColors.greenLight : null,
          ),
        ),
        IconButton(
          onPressed: () async {
            final name = '${category.label} ${euros(entry.amount)}';
            if (await confirmDelete(context, 'Delete $name?')) onDelete();
          },
          tooltip: 'Delete ${category.label}',
          iconSize: 16,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}

/// Where the month's money went, the largest part first.
class _SpendingCard extends StatelessWidget {
  const _SpendingCard(this.summary);

  final MonthSummary summary;

  @override
  Widget build(BuildContext context) {
    final parts = summary.spendingByCategory;
    return AppCard(
      label: '📊 Where it went in ${monthName(summary.month)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (parts.isEmpty)
            const Text(
              'Add what you spend, and the biggest part shows up here first.',
              style: AppText.small,
            ),
          for (final (category, amount) in parts)
            Column(
              spacing: 4,
              children: [
                SpacedText(
                  category.label,
                  '${euros(amount)} · ${percentOf(amount, summary.spending)}%',
                ),
                ProgressBar(
                  percent: percentOf(amount, summary.spending),
                  color: Color(category.color),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Earned and spent, month by month.
class _HistoryCard extends StatelessWidget {
  const _HistoryCard(this.months);

  final List<MonthSummary> months;

  @override
  Widget build(BuildContext context) {
    final largest = months
        .expand((month) => [month.income, month.spending])
        .reduce((a, b) => a > b ? a : b);
    return AppCard(
      label: '📅 Month by month',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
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
      ),
    );
  }
}
