import '../catalogue/money_categories.dart';
import '../models/money.dart';
import 'dates.dart';

MoneyCategory categoryOf(MoneyEntry entry) => moneyCategories.firstWhere(
  (category) => category.id == entry.category,
  orElse: () => moneyCategories.last,
);

/// The place, or the kind of money when there is none.
String entryName(MoneyEntry entry) {
  final label = categoryOf(entry).label;
  return entry.place.isNotEmpty
      ? entry.place
      : label.substring(label.indexOf(' ') + 1);
}

/// The shares that belong to [entry].
List<MoneyShare> sharesOf(Money money, MoneyEntry entry) => [
  for (final share in money.shares)
    if (share.entryId == entry.id) share,
];

/// What [entry] cost you: the amount without the parts of the others. Whether
/// they already paid you back does not matter here.
num ownPartOf(Money money, MoneyEntry entry) => roundCents(
  sharesOf(money, entry).fold(entry.amount, (sum, s) => sum - s.amount),
);

/// Splits [amount] into [parts] that differ by at most one cent and add up to
/// it exactly.
List<num> splitEvenly(num amount, int parts) {
  final cents = (amount * 100).round();
  return [
    for (var i = 0; i < parts; i++)
      (cents ~/ parts + (i < cents % parts ? 1 : 0)) / 100,
  ];
}

/// Names typed with commas between them, each one once.
List<String> namesIn(String text) {
  final names = <String, String>{};
  for (final part in text.split(RegExp('[,;\n]'))) {
    if (part.trim().isNotEmpty) {
      names.putIfAbsent(part.trim().toLowerCase(), part.trim);
    }
  }
  return names.values.toList();
}

/// Everything one person had a part in.
class PersonDebt {
  const PersonDebt(this.name, this.shares);

  final String name;

  /// The open ones first, and then the latest first.
  final List<(MoneyEntry, MoneyShare)> shares;

  num get left => roundCents(shares.fold(0, (sum, s) => sum + s.$2.left));
  int get openCount => shares.where((s) => !s.$2.isSettled).length;
  bool get isSettled => openCount == 0;
}

/// The people you paid for, the ones who owe you most first. "Alex" and "alex"
/// are the same person.
List<PersonDebt> debtsOf(Money money) {
  final entries = {for (final entry in money.entries) entry.id: entry};
  final people = <String, List<(MoneyEntry, MoneyShare)>>{};
  for (final share in money.shares) {
    final entry = entries[share.entryId];
    if (entry == null) continue;
    people.putIfAbsent(share.person.toLowerCase(), () => []).add((
      entry,
      share,
    ));
  }
  return [
    for (final shares in people.values)
      PersonDebt(
        shares.first.$2.person,
        shares..sort(
          (a, b) => a.$2.isSettled == b.$2.isSettled
              ? b.$1.date.compareTo(a.$1.date)
              : a.$2.isSettled
              ? 1
              : -1,
        ),
      ),
  ]..sort((a, b) => b.left.compareTo(a.left));
}

/// Sums of cents like 0.1 + 0.2 pick up tiny errors; this removes them.
num roundCents(num amount) => (amount * 100).round() / 100;

/// One month added up. Of a group entry, only your own part is spending.
class MonthSummary {
  MonthSummary(this.month, this._money)
    : entries = [
        for (final entry in _money.entries)
          if (monthOf(entry.date) == month) entry,
      ]..sort((a, b) => b.date.compareTo(a.date));

  final Money _money;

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

  /// What was spent at each place, the largest first. "Aldi" and "aldi" are the
  /// same place. The name is empty for entries without one.
  List<(String, num)> get spendingByPlace {
    final places = <String, List<MoneyEntry>>{};
    for (final entry in entries) {
      if (categoryOf(entry).isIncome) continue;
      places.putIfAbsent(entry.place.toLowerCase(), () => []).add(entry);
    }
    return [for (final at in places.values) (at.first.place, _sum(at))]
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  num _sum(Iterable<MoneyEntry> entries) => roundCents(
    entries.fold(0, (sum, entry) => sum + ownPartOf(_money, entry)),
  );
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
