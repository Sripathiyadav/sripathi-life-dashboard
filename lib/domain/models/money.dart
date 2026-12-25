/// Everything on the Money page. All amounts are typed in the app; none of them
/// belong in the code.
class Money {
  const Money({
    this.loan = const Loan(),
    this.rent = 0,
    this.entries = const [],
    this.shares = const [],
  });

  final Loan loan;

  /// The rent of one month, or 0 when it is not filled in.
  final num rent;
  final List<MoneyEntry> entries;

  /// What others owe you for entries you paid for the group.
  final List<MoneyShare> shares;

  Money copyWith({
    Loan? loan,
    num? rent,
    List<MoneyEntry>? entries,
    List<MoneyShare>? shares,
  }) => Money(
    loan: loan ?? this.loan,
    rent: rent ?? this.rent,
    entries: entries ?? this.entries,
    shares: shares ?? this.shares,
  );
}

/// The loan, in its own currency: it is not mixed with the monthly money.
class Loan {
  const Loan({this.total = 0, this.paid = 0, this.repaymentStart = ''});

  final num total;
  final num paid;

  /// The day repayment starts as `YYYY-MM-DD`, or empty.
  final String repaymentStart;

  num get left => total > paid ? total - paid : 0;

  Loan copyWith({num? total, num? paid, String? repaymentStart}) => Loan(
    total: total ?? this.total,
    paid: paid ?? this.paid,
    repaymentStart: repaymentStart ?? this.repaymentStart,
  );
}

/// Money that came in or went out on one day.
class MoneyEntry {
  const MoneyEntry({
    required this.id,
    required this.date,
    required this.category,
    required this.amount,
    this.place = '',
    this.note = '',
  });

  final int id;

  /// `YYYY-MM-DD`.
  final String date;

  /// Id of a [MoneyCategory].
  final String category;

  /// All that was paid, also when it was for a group.
  final num amount;

  /// The shop, restaurant or person the money went to or came from.
  final String place;
  final String note;
}

/// The part of one person in an entry that you paid for a group.
class MoneyShare {
  const MoneyShare({
    required this.id,
    required this.entryId,
    required this.person,
    required this.amount,
    this.paidBack = 0,
  });

  final int id;

  /// The [MoneyEntry] it belongs to.
  final int entryId;
  final String person;
  final num amount;

  /// What you already got back.
  final num paidBack;

  /// In whole cents, or 0.30 - 0.10 would leave a tiny rest.
  num get left =>
      amount > paidBack ? ((amount - paidBack) * 100).round() / 100 : 0;
  bool get isSettled => left == 0;

  MoneyShare copyWith({num? amount, num? paidBack}) => MoneyShare(
    id: id,
    entryId: entryId,
    person: person,
    amount: amount ?? this.amount,
    paidBack: paidBack ?? this.paidBack,
  );
}

class MoneyCategory {
  const MoneyCategory(
    this.id,
    this.label, {
    required this.color,
    this.isIncome = false,
  });

  /// Saved with every entry, so never change it.
  final String id;
  final String label;
  final int color;
  final bool isIncome;
}
