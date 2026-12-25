import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/catalogue/money_categories.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/money.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/money_rules.dart';
import '../../domain/rules/numbers.dart';

/// How many months the comparison shows.
const _comparedMonths = 6;

/// Everything the Money page shows.
class MoneyState {
  MoneyState({required this.data, required this.month})
    : summary = MonthSummary(month, data.money.entries);

  final AppData data;

  /// The month on screen, as `YYYY-MM`.
  final String month;
  final MonthSummary summary;

  String get today => data.today;
  Money get money => data.money;
  Loan get loan => money.loan;
  bool get isThisMonth => month == monthOf(today);

  /// Days until the loan has to be paid back, or null without a date.
  int? get daysToRepayment => loan.repaymentStart.isEmpty
      ? null
      : daysBetween(today, loan.repaymentStart);

  /// True when the rent is known but not in this month's list yet.
  bool get canAddRent => money.rent > 0 && !summary.hasRent;

  /// The months up to the one on screen that have entries, the latest first.
  List<MonthSummary> get history => [
    for (var i = 0; i < _comparedMonths; i++)
      MonthSummary(addMonths(month, -i), money.entries),
  ].where((summary) => summary.entries.isNotEmpty).toList();
}

final moneyViewModelProvider =
    NotifierProvider.autoDispose<MoneyViewModel, MoneyState>(
      MoneyViewModel.new,
    );

class MoneyViewModel extends PageViewModel<MoneyState> {
  String? _month;

  @override
  MoneyState stateFor(AppData data) =>
      MoneyState(data: data, month: _month ?? monthOf(data.today));

  void showPreviousMonth() => _show(addMonths(state.month, -1));
  void showNextMonth() => _show(addMonths(state.month, 1));

  void _show(String month) {
    _month = month;
    refresh();
  }

  /// Adds the entry from the form and shows its month. False when [amount] is
  /// not a number above 0.
  bool addEntry({
    required String category,
    required String amount,
    required String date,
    required String note,
  }) {
    final value = parseAmount(amount);
    if (value == null || value <= 0) return false;
    _month = monthOf(date);
    _addEntry(category, value, date, note.trim());
    return true;
  }

  /// Puts the rent into the month on screen: today, or its first day.
  void addRent() {
    final date = state.isThisMonth ? data.today : '${state.month}-01';
    _addEntry(rentCategoryId, data.money.rent, date, '');
  }

  void deleteEntry(MoneyEntry entry) => _update(
    (money) => money.copyWith(
      entries: [
        for (final e in money.entries)
          if (e.id != entry.id) e,
      ],
    ),
  );

  void setRent(String text) =>
      _update((money) => money.copyWith(rent: parseAmount(text) ?? 0));

  void setLoanTotal(String text) =>
      _editLoan((loan) => loan.copyWith(total: parseAmount(text) ?? 0));

  void setLoanPaid(String text) =>
      _editLoan((loan) => loan.copyWith(paid: parseAmount(text) ?? 0));

  void setRepaymentStart(String date) =>
      _editLoan((loan) => loan.copyWith(repaymentStart: date));

  void _addEntry(String category, num amount, String date, String note) =>
      _update(
        (money) => money.copyWith(
          entries: [
            ...money.entries,
            MoneyEntry(
              id: newId(ref),
              date: date,
              category: category,
              amount: amount,
              note: note,
            ),
          ],
        ),
      );

  void _editLoan(Loan Function(Loan loan) change) =>
      _update((money) => money.copyWith(loan: change(money.loan)));

  void _update(Money Function(Money money) change) =>
      update((data) => data.copyWith(money: change(data.money)));
}
