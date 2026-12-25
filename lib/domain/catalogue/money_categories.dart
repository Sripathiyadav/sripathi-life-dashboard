import '../models/money.dart';

/// Where money comes from and goes to. Amounts are typed in the app.
const moneyCategories = [
  MoneyCategory('warehouse', '📦 Warehouse', color: 0xFF6CC5A6, isIncome: true),
  MoneyCategory(
    'otherIncome',
    '💶 Other income',
    color: 0xFF9BE0C8,
    isIncome: true,
  ),
  MoneyCategory(rentCategoryId, '🏠 Rent', color: 0xFF8ACBFF),
  MoneyCategory('food', '🛒 Food', color: 0xFFDDB273),
  MoneyCategory('transport', '🚆 Transport', color: 0xFF7FD6D9),
  MoneyCategory('health', '🩺 Insurance & health', color: 0xFFC3A6F0),
  MoneyCategory('study', '🎓 Uni & learning', color: 0xFF9BB4F5),
  MoneyCategory('fun', '🎉 Fun & shopping', color: 0xFFF0A6C8),
  MoneyCategory('other', '🧾 Other', color: 0xFFB9C7D4),
];

const rentCategoryId = 'rent';

/// The signs shown with the monthly money and with the loan.
const everydayCurrency = '€';
const loanCurrency = '₹';
