import 'dart:math' as math;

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
  MoneyState({
    required this.data,
    required this.month,
    this.openPerson,
    this.openEntryId,
    this.byPlace = true,
  }) : summary = MonthSummary(month, data.money);

  final AppData data;

  /// The month on screen, as `YYYY-MM`.
  final String month;
  final MonthSummary summary;

  /// The person whose shares are open, in small letters, or null.
  final String? openPerson;

  /// The entry whose details are open, or null.
  final int? openEntryId;

  /// Spending is listed by place, or by kind.
  final bool byPlace;

  List<PersonDebt> get people => debtsOf(money);
  num get owedToYou => people.fold(0, (sum, person) => sum + person.left);
  bool isOpen(PersonDebt person) => person.name.toLowerCase() == openPerson;

  /// The places used last, to pick from in the form.
  List<String> get recentPlaces {
    final latest = [...money.entries]..sort((a, b) => b.date.compareTo(a.date));
    final places = <String, String>{};
    for (final entry in latest) {
      if (entry.place.isEmpty || categoryOf(entry).isIncome) continue;
      places.putIfAbsent(entry.place.toLowerCase(), () => entry.place);
    }
    return places.values.take(6).toList();
  }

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
      MonthSummary(addMonths(month, -i), money),
  ].where((summary) => summary.entries.isNotEmpty).toList();
}

final moneyViewModelProvider =
    NotifierProvider.autoDispose<MoneyViewModel, MoneyState>(
      MoneyViewModel.new,
    );

class MoneyViewModel extends PageViewModel<MoneyState> {
  String? _month;
  String? _openPerson;
  int? _openEntryId;
  var _byPlace = true;

  @override
  MoneyState stateFor(AppData data) => MoneyState(
    data: data,
    month: _month ?? monthOf(data.today),
    openPerson: _openPerson,
    openEntryId: _openEntryId,
    byPlace: _byPlace,
  );

  void showPreviousMonth() => _show(addMonths(state.month, -1));
  void showNextMonth() => _show(addMonths(state.month, 1));

  void showThisMonth() => _show(null);

  void _show(String? month) {
    _month = month;
    refresh();
  }

  void showByPlace(bool byPlace) {
    _byPlace = byPlace;
    refresh();
  }

  /// Opens the shares of a person, or closes them again.
  void togglePerson(PersonDebt person) {
    final name = person.name.toLowerCase();
    _openPerson = _openPerson == name ? null : name;
    refresh();
  }

  /// Opens the details of an entry, or closes them again.
  void toggleEntry(MoneyEntry entry) {
    _openEntryId = _openEntryId == entry.id ? null : entry.id;
    refresh();
  }

  /// Opens the month of an entry with its details.
  void showEntry(int id) {
    final entry = data.money.entries.where((e) => e.id == id).firstOrNull;
    if (entry == null) return;
    _openEntryId = id;
    _show(monthOf(entry.date));
  }

  /// Opens the shares of a person, by the name in small letters.
  void showPerson(String name) {
    _openPerson = name;
    refresh();
  }

  /// Adds the entry from the form and shows its month. [people] are the others
  /// you paid for; the amount is split evenly between them, and you when
  /// [withMe] is true. False when [amount] is not a number above 0.
  bool addEntry({
    required String category,
    required String amount,
    required String date,
    String place = '',
    String note = '',
    List<String> people = const [],
    bool withMe = true,
  }) {
    final value = parseAmount(amount);
    if (value == null || value <= 0) return false;
    _month = monthOf(date);
    final entry = MoneyEntry(
      id: _newEntryId(),
      date: date,
      category: category,
      amount: value,
      place: place.trim(),
      note: note.trim(),
    );
    final parts = splitEvenly(value, people.length + (withMe ? 1 : 0));
    // A share gets the first free id from the entry's id on.
    var id = entry.id;
    final taken = {for (final share in data.money.shares) share.id};
    final shares = [
      for (final (i, person) in people.indexed)
        MoneyShare(
          id: _freeId(id++, taken),
          entryId: entry.id,
          person: person,
          amount: parts[i],
        ),
    ];
    _update(
      (money) => money.copyWith(
        entries: [...money.entries, entry],
        shares: [...money.shares, ...shares],
      ),
    );
    return true;
  }

  /// Puts the rent into the month on screen: today, or its first day.
  void addRent() {
    final date = state.isThisMonth ? data.today : '${state.month}-01';
    final entry = MoneyEntry(
      id: _newEntryId(),
      date: date,
      category: rentCategoryId,
      amount: data.money.rent,
    );
    _update((money) => money.copyWith(entries: [...money.entries, entry]));
  }

  /// Two entries added within one millisecond still need their own ids.
  int _newEntryId() =>
      _freeId(newId(ref), {for (final entry in data.money.entries) entry.id});

  /// The first id from [id] on that is not in [taken], which then holds it.
  static int _freeId(int id, Set<int> taken) {
    while (!taken.add(id)) {
      id++;
    }
    return id;
  }

  /// What others owe you for it goes too.
  void deleteEntry(MoneyEntry entry) => _update(
    (money) => money.copyWith(
      entries: [
        for (final e in money.entries)
          if (e.id != entry.id) e,
      ],
      shares: [
        for (final share in money.shares)
          if (share.entryId != entry.id) share,
      ],
    ),
  );

  void setShareAmount(MoneyShare share, String text) =>
      _editShare(share, (s) => s.copyWith(amount: parseAmount(text) ?? 0));

  /// Adds a part that was paid back, up to the whole share.
  void addPayback(MoneyShare share, String text) {
    final amount = parseAmount(text) ?? 0;
    if (amount <= 0) return;
    _editShare(
      share,
      (s) => s.copyWith(
        paidBack: math.min(s.amount, roundCents(s.paidBack + amount)),
      ),
    );
  }

  /// Marks a share as paid back in full, or opens it again.
  void toggleSettled(MoneyShare share) => _editShare(
    share,
    (s) => s.copyWith(paidBack: s.isSettled ? 0 : s.amount),
  );

  /// The person paid everything back at once.
  void settle(PersonDebt person) {
    final ids = {for (final (_, share) in person.shares) share.id};
    _editShares((s) => ids.contains(s.id) ? s.copyWith(paidBack: s.amount) : s);
  }

  void _editShare(
    MoneyShare share,
    MoneyShare Function(MoneyShare share) change,
  ) => _editShares((s) => s.id == share.id ? change(s) : s);

  void _editShares(MoneyShare Function(MoneyShare share) change) =>
      _update((money) => money.copyWith(shares: [...money.shares.map(change)]));

  void setRent(String text) =>
      _update((money) => money.copyWith(rent: parseAmount(text) ?? 0));

  void setLoanTotal(String text) =>
      _editLoan((loan) => loan.copyWith(total: parseAmount(text) ?? 0));

  void setLoanPaid(String text) =>
      _editLoan((loan) => loan.copyWith(paid: parseAmount(text) ?? 0));

  void setRepaymentStart(String date) =>
      _editLoan((loan) => loan.copyWith(repaymentStart: date));

  void _editLoan(Loan Function(Loan loan) change) =>
      _update((money) => money.copyWith(loan: change(money.loan)));

  void _update(Money Function(Money money) change) =>
      update((data) => data.copyWith(money: change(data.money)));
}
