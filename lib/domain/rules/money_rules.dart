import '../catalogue/money_categories.dart';
import '../models/money.dart';
import 'dates.dart';

MoneyCategory categoryOf(MoneyEntry entry) => moneyCategories.firstWhere(
  (category) => category.id == entry.category,
  orElse: () => moneyCategories.last,
);

/// One month added up.
class MonthSummary {
  MonthSummary(this.month, List<MoneyEntry> all)
    : entries = [
        for (final entry in all)
          if (monthOf(entry.date) == month) entry,
      ]..sort((a, b) => b.date.compareTo(a.date));

  /// `YYYY-MM`.
  final String month;

  /// The latest first.
  final List<MoneyEntry> entries;

  num get income => _sum(entries.where((e) => categoryOf(e).isIncome));
  num get spending => _sum(entries.where((e) => !categoryOf(e).isIncome));
  num get left => income - spending;

  num totalOf(MoneyCategory category) =>
      _sum(entries.where((e) => categoryOf(e) == category));

  /// What was spent per category, the largest first.
  List<(MoneyCategory, num)> get spendingByCategory => [
    for (final category in moneyCategories)
      if (!category.isIncome && totalOf(category) > 0)
        (category, totalOf(category)),
  ]..sort((a, b) => b.$2.compareTo(a.$2));

  bool get hasRent => entries.any((e) => e.category == rentCategoryId);

  static num _sum(Iterable<MoneyEntry> entries) =>
      entries.fold(0, (sum, entry) => sum + entry.amount);
}

/// "1,234.50" for euros, "12,34,567" with [indian] grouping.
String amountText(num amount, {bool indian = false}) {
  final cents = (amount.abs() * 100).round();
  final whole = '${cents ~/ 100}';
  final rest = cents % 100;
  // Three digits at the end; before that groups of three, or of two in India.
  final head = whole.length > 3 ? whole.substring(0, whole.length - 3) : '';
  final groups = indian
      ? RegExp(r'\B(?=(\d{2})+$)')
      : RegExp(r'\B(?=(\d{3})+$)');
  final grouped = head.isEmpty
      ? whole
      : '${head.replaceAll(groups, ',')},${whole.substring(whole.length - 3)}';
  final decimals = rest == 0 ? '' : '.${'$rest'.padLeft(2, '0')}';
  return '${amount < 0 ? '-' : ''}$grouped$decimals';
}

/// An amount in the currency of everyday life.
String euros(num amount) =>
    '${amount < 0 ? '-' : ''}$everydayCurrency${amountText(amount.abs())}';

/// An amount of the loan.
String rupees(num amount) => '$loanCurrency${amountText(amount, indian: true)}';
