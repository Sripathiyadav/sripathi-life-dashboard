import '../models/money.dart';

/// Where money comes from and goes to. Amounts are typed in the app.
const moneyCategories = [
  MoneyCategory('warehouse', 'Warehouse', isIncome: true),
  MoneyCategory('otherIncome', 'Other income', isIncome: true),
  MoneyCategory(rentCategoryId, 'Rent'),
  MoneyCategory('food', 'Food'),
  MoneyCategory('transport', 'Transport'),
  MoneyCategory('health', 'Insurance & health'),
  MoneyCategory('study', 'Uni & learning'),
  MoneyCategory('fun', 'Fun & shopping'),
  MoneyCategory('other', 'Other'),
];

const rentCategoryId = 'rent';

/// The signs shown with the monthly money and with the loan.
const everydayCurrency = '€';
const loanCurrency = '₹';
