/// What you wrote about one day.
class JournalEntry {
  const JournalEntry({required this.date, required this.text});

  /// `YYYY-MM-DD`. It is also the id, so a day has one entry.
  final String date;
  final String text;

  /// The first line that says something.
  String get firstLine => text
      .split('\n')
      .map((line) => line.trim())
      .firstWhere((line) => line.isNotEmpty, orElse: () => '');
}
