/// Everything on the Money page. All amounts are typed in the app; none of them
/// belong in the code.
class Money {
  const Money({
    this.loan = const Loan(),
    this.rent = 0,
    this.entries = const [],
  });

  final Loan loan;

  /// The rent of one month, or 0 when it is not filled in.
  final num rent;
  final List<MoneyEntry> entries;

  Money copyWith({Loan? loan, num? rent, List<MoneyEntry>? entries}) => Money(
    loan: loan ?? this.loan,
    rent: rent ?? this.rent,
    entries: entries ?? this.entries,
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
    this.note = '',
  });

  final int id;

  /// `YYYY-MM-DD`.
  final String date;

  /// Id of a [MoneyCategory].
  final String category;
  final num amount;
  final String note;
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
