import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/money_categories.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/money_rules.dart';
import '../../domain/rules/review_rules.dart';
import '../../domain/rules/xp_rules.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import 'money_view_model.dart';

/// The loan: what is left, and when repayment starts.
class LoanCard extends StatelessWidget {
  const LoanCard({super.key, required this.state, required this.viewModel});

  final MoneyState state;
  final MoneyViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final loan = state.loan;
    final days = state.daysToRepayment;
    final hasLoan = loan.total > 0;
    return AppCard(
      label: '🏦 Loan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (hasLoan) ...[
            Text(
              '${rupees(loan.left)} left',
              style: AppText.number.copyWith(color: AppColors.amberLight),
            ),
            SpacedText(
              '${rupees(loan.paid)} of ${rupees(loan.total)} paid back',
              '${percentOf(loan.paid, loan.total)}%',
            ),
            ProgressBar(
              percent: percentOf(loan.paid, loan.total),
              color: AppColors.green,
            ),
          ] else
            const Text(
              'Type the amount once. It stays in this browser and in your '
              'backups.',
              style: AppText.small,
            ),
          if (days != null)
            Text(
              days > 0
                  ? '⏳ Repayment starts in $days days, on '
                        '${fullDate(loan.repaymentStart)}'
                  : 'Repayment started on ${fullDate(loan.repaymentStart)}',
              style: AppText.body,
            ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: _amount('Total', loan.total, viewModel.setLoanTotal),
              ),
              Expanded(
                child: _amount('Paid back', loan.paid, viewModel.setLoanPaid),
              ),
            ],
          ),
          Labelled(
            label: 'Repayment starts',
            child: DateField(
              name: 'Repayment starts',
              value: loan.repaymentStart,
              today: state.today,
              onChanged: viewModel.setRepaymentStart,
            ),
          ),
        ],
      ),
    );
  }

  Widget _amount(String label, num value, ValueChanged<String> onChanged) =>
      Labelled(
        label: '$label in $loanCurrency',
        child: AppTextField(
          name: label,
          initialValue: value == 0 ? '' : numberText(value),
          numbersOnly: true,
          onChanged: onChanged,
        ),
      );
}
