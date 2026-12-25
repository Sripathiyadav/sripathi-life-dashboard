import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/money_categories.dart';
import '../../domain/models/money.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/form_widgets.dart';

/// Returns false when the amount is not a number.
typedef AddEntry = bool Function({
  required String category,
  required String amount,
  required String date,
  required String note,
});

/// The form for money that came in or went out.
class EntryForm extends StatefulWidget {
  const EntryForm({super.key, required this.today, required this.onAdd});

  final String today;
  final AddEntry onAdd;

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  var _isIncome = false;
  late var _category = _categories.first.id;
  late var _date = widget.today;
  var _amount = '';
  var _note = '';
  var _failed = false;
  var _round = 0;

  List<MoneyCategory> get _categories => [
    for (final category in moneyCategories)
      if (category.isIncome == _isIncome) category,
  ];

  void _setIncome(bool isIncome) => setState(() {
    _isIncome = isIncome;
    _category = _categories.first.id;
  });

  void _add() {
    final added = widget.onAdd(
      category: _category,
      amount: _amount,
      date: _date,
      note: _note,
    );
    setState(() {
      _failed = !added;
      if (!added) return;
      _amount = '';
      _note = '';
      _round++; // new keys give fresh fields
    });
  }

  @override
  Widget build(BuildContext context) => AppCard(
    label: 'Add money',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Wrap(
          spacing: 8,
          children: [
            ChoicePill(
              text: 'Spent',
              selected: !_isIncome,
              onTap: () => _setIncome(false),
            ),
            ChoicePill(
              text: 'Earned',
              selected: _isIncome,
              color: AppColors.green,
              onTap: () => _setIncome(true),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: AppTextField(
                key: ValueKey('amount $_round'),
                name: 'Amount in $everydayCurrency',
                initialValue: '',
                hint: 'Amount in $everydayCurrency',
                numbersOnly: true,
                onChanged: (text) => _amount = text,
                onSubmitted: _add,
              ),
            ),
            Expanded(
              child: AppDropdown(
                name: 'Category',
                value: _category,
                options: {for (final c in _categories) c.id: c.label},
                onChanged: (id) => setState(() => _category = id),
              ),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: DateField(
                name: 'Day',
                value: _date,
                today: widget.today,
                canClear: false,
                onChanged: (date) => setState(() => _date = date),
              ),
            ),
            Expanded(
              child: AppTextField(
                key: ValueKey('note $_round'),
                name: 'Note',
                initialValue: '',
                hint: 'Note (optional)',
                onChanged: (text) => _note = text,
                onSubmitted: _add,
              ),
            ),
          ],
        ),
        if (_failed)
          Text(
            'Type an amount above 0 first.',
            style: AppText.small.copyWith(color: AppColors.redLight),
          ),
        FilledButton(onPressed: _add, child: const Text('Add')),
      ],
    ),
  );
}
