import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/journal_entry.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/journal_rules.dart' as rules;

/// Everything the Journal page shows.
class JournalState {
  const JournalState({
    required this.data,
    required this.date,
    required this.search,
  });

  final AppData data;

  /// The day whose entry is open.
  final String date;
  final String search;

  bool get isToday => date == data.today;
  String get text => rules.journalTextOf(data, date);

  /// All other days with an entry that fits the search, the latest first.
  List<JournalEntry> get earlier =>
      rules.earlierEntries(data, date: data.today, search: search);

  /// How many there are without the search.
  int get earlierCount => rules.earlierEntries(data, date: data.today).length;
}

final journalViewModelProvider =
    NotifierProvider.autoDispose<JournalViewModel, JournalState>(
      JournalViewModel.new,
    );

class JournalViewModel extends PageViewModel<JournalState> {
  /// Null for today, so that the page moves on at midnight.
  String? _date;
  var _search = '';

  @override
  JournalState stateFor(AppData data) =>
      JournalState(data: data, date: _date ?? data.today, search: _search);

  void openDay(String date) {
    _date = date == data.today ? null : date;
    refresh();
  }

  void showToday() => openDay(data.today);
  void showPreviousDay() => openDay(addDays(state.date, -1));

  /// There is nothing to write about tomorrow yet.
  void showNextDay() {
    if (!state.isToday) openDay(addDays(state.date, 1));
  }

  void search(String text) {
    _search = text;
    refresh();
  }

  void write(String text) {
    final date = state.date;
    update((data) => rules.writeJournal(data, date, text));
  }

  /// Puts [question] on a new line, with room for the answer below it.
  void ask(String question) {
    final before = state.text.trimRight();
    write('${before.isEmpty ? '' : '$before\n\n'}$question\n');
  }
}
