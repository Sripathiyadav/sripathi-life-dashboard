import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/money_categories.dart';
import '../../domain/models/money.dart';
import '../../domain/rules/money_rules.dart';
import '../../domain/rules/numbers.dart';
import '../../shared/widgets/form_widgets.dart';

/// Returns false when the amount is not a number.
typedef AddEntry = bool Function({
  required String category,
  required String amount,
  required String date,
  String place,
  String note,
  List<String> people,
  bool withMe,
});

/// The form for money that came in or went out, also for a whole group.
class EntryForm extends StatefulWidget {
  const EntryForm({
    super.key,
    required this.isIncome,
    required this.today,
    required this.recentPlaces,
    required this.knownPeople,
    required this.onAdd,
    required this.onAdded,
  });

  final bool isIncome;
  final String today;

  /// To pick from instead of typing.
  final List<String> recentPlaces;
  final List<String> knownPeople;
  final AddEntry onAdd;

  /// Called when the entry is saved.
  final VoidCallback onAdded;

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  late var _category = _categories.first.id;
  late var _date = widget.today;
  var _amount = '';
  var _place = '';
  var _note = '';
  var _failed = false;

  var _isGroup = false;
  var _typedPeople = '';
  final _pickedPeople = <String>{};
  var _withMe = true;

  /// A picked place needs a fresh field to show up in it.
  var _placeRound = 0;

  List<MoneyCategory> get _categories => [
    for (final category in moneyCategories)
      if (category.isIncome == widget.isIncome) category,
  ];

  List<String> get _people =>
      _isGroup ? namesIn([..._pickedPeople, _typedPeople].join(',')) : const [];

  void _add() {
    final added = widget.onAdd(
      category: _category,
      amount: _amount,
      date: _date,
      place: _place,
      note: _note,
      people: _people,
      withMe: _withMe,
    );
    setState(() => _failed = !added);
    if (added) widget.onAdded();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Labelled(
        label: 'Amount in $everydayCurrency',
        child: AppTextField(
          name: 'Amount in $everydayCurrency',
          initialValue: '',
          hint: _isGroup ? 'The whole bill' : 'How much?',
          numbersOnly: true,
          autofocus: true,
          onChanged: (text) => setState(() => _amount = text),
          onSubmitted: _add,
        ),
      ),
      Labelled(
        label: widget.isIncome ? 'From' : 'Where',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            AppTextField(
              key: ValueKey(_placeRound),
              name: widget.isIncome ? 'From' : 'Where',
              initialValue: _place,
              hint: widget.isIncome
                  ? 'Company or person'
                  : 'Shop, restaurant, website...',
              onChanged: (text) => _place = text,
              onSubmitted: _add,
            ),
            if (!widget.isIncome && widget.recentPlaces.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final place in widget.recentPlaces)
                    ChoicePill(
                      text: place,
                      selected: place == _place,
                      onTap: () => setState(() {
                        _place = place;
                        _placeRound++;
                      }),
                    ),
                ],
              ),
          ],
        ),
      ),
      Row(
        spacing: 8,
        children: [
          Expanded(
            child: Labelled(
              label: 'Kind',
              child: AppDropdown(
                name: 'Kind',
                value: _category,
                options: {for (final c in _categories) c.id: c.label},
                onChanged: (id) => setState(() => _category = id),
              ),
            ),
          ),
          Expanded(
            child: Labelled(
              label: 'Day',
              child: DateField(
                name: 'Day',
                value: _date,
                today: widget.today,
                canClear: false,
                onChanged: (date) => setState(() => _date = date),
              ),
            ),
          ),
        ],
      ),
      if (!widget.isIncome) ...[
        Wrap(
          spacing: 8,
          children: [
            ChoicePill(
              text: 'Only for me',
              selected: !_isGroup,
              onTap: () => setState(() => _isGroup = false),
            ),
            ChoicePill(
              text: 'I paid for a group',
              selected: _isGroup,
              onTap: () => setState(() => _isGroup = true),
            ),
          ],
        ),
        if (_isGroup) _group(),
      ],
      Labelled(
        label: 'Note (optional)',
        child: AppTextField(
          name: 'Note',
          initialValue: '',
          onChanged: (text) => _note = text,
          onSubmitted: _add,
        ),
      ),
      if (_failed)
        Text(
          'Type an amount above 0 first.',
          style: AppText.small.copyWith(color: AppColors.redLight),
        ),
      FilledButton(onPressed: _add, child: const Text('Add')),
    ],
  );

  Widget _group() => Labelled(
    label: 'Who else was there?',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (widget.knownPeople.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final person in widget.knownPeople)
                ChoicePill(
                  text: person,
                  selected: _pickedPeople.contains(person),
                  onTap: () => setState(() {
                    if (!_pickedPeople.remove(person)) {
                      _pickedPeople.add(person);
                    }
                  }),
                ),
            ],
          ),
        AppTextField(
          name: 'People',
          initialValue: '',
          hint: 'Names, with commas between them',
          onChanged: (text) => setState(() => _typedPeople = text),
        ),
        Wrap(
          spacing: 8,
          children: [
            ChoicePill(
              text: 'I had a share too',
              selected: _withMe,
              onTap: () => setState(() => _withMe = true),
            ),
            ChoicePill(
              text: 'All of it was for them',
              selected: !_withMe,
              onTap: () => setState(() => _withMe = false),
            ),
          ],
        ),
        Text(_splitText, style: AppText.small),
      ],
    ),
  );

  String get _splitText {
    final people = _people;
    final amount = parseAmount(_amount) ?? 0;
    if (people.isEmpty || amount <= 0) {
      return 'The bill is split evenly. You can change single shares later.';
    }
    final each = splitEvenly(amount, people.length + (_withMe ? 1 : 0)).first;
    return '${euros(each)} each. ${people.join(', ')} '
        '${people.length == 1 ? 'owes' : 'owe'} you that. You can change '
        'single shares later.';
  }
}
