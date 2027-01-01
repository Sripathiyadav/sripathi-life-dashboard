import '../models/app_data.dart';
import '../models/journal_entry.dart';

/// What you wrote on [date], or an empty text.
String journalTextOf(AppData data, String date) =>
    data.journal
        .where((entry) => entry.date == date)
        .map((entry) => entry.text)
        .firstOrNull ??
    '';

/// Changes the entry of [date]. An entry without text is removed.
AppData writeJournal(AppData data, String date, String text) => data.copyWith(
  journal: [
    for (final entry in data.journal)
      if (entry.date != date) entry,
    if (text.trim().isNotEmpty) JournalEntry(date: date, text: text),
  ]..sort((a, b) => a.date.compareTo(b.date)),
);

/// The entries before [date] that contain [search], the latest first.
List<JournalEntry> earlierEntries(
  AppData data, {
  required String date,
  String search = '',
}) => [
  for (final entry in data.journal.reversed)
    if (entry.date.compareTo(date) < 0 &&
        entry.text.toLowerCase().contains(search.trim().toLowerCase()))
      entry,
];
