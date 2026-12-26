/// Days are kept as `YYYY-MM-DD` text. That sorts correctly, is easy to read
/// in the saved data, and never shifts with the time zone.
library;

const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

const _weekdayLongNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// The day of [date] on this device's clock.
String dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// [key] as a UTC date, so that every day is exactly 24 hours long.
DateTime _utc(String key) => DateTime.parse('${key}T00:00:00Z');

/// Whole days from one day to another; negative when [to] is earlier.
int daysBetween(String from, String to) =>
    _utc(to).difference(_utc(from)).inDays;

String addDays(String key, int days) =>
    dateKey(_utc(key).add(Duration(days: days)));

/// Monday is 0, Sunday is 6.
int weekdayOf(String key) => _utc(key).weekday - 1;

/// The Monday of the week that contains [key].
String weekKeyOf(String key) => addDays(key, -weekdayOf(key));

/// The seven days of the week that contains [key], Monday first.
List<String> weekDays(String key) => [
  for (var i = 0; i < 7; i++) addDays(weekKeyOf(key), i),
];

/// The days of [month] (`YYYY-MM`) in whole weeks, Monday first. The first and
/// the last week can reach into the months next to it.
List<String> monthGrid(String month) {
  final first = weekKeyOf('$month-01');
  final last = addDays('${addMonths(month, 1)}-01', -1);
  final days = daysBetween(first, last) + 7 - weekdayOf(last);
  return [for (var i = 0; i < days; i++) addDays(first, i)];
}

/// "Friday, 25 December"
String longDate(String key) =>
    '${_weekdayLongNames[weekdayOf(key)]}, ${dayOfMonth(key)} '
    '${_monthNames[_utc(key).month - 1]}';

/// "25 Dec"
String shortDate(String key) =>
    '${dayOfMonth(key)} ${_monthNames[_utc(key).month - 1].substring(0, 3)}';

/// "16 Feb 2027"
String fullDate(String key) => '${shortDate(key)} ${yearOf(key)}';

/// The month of [key] as `YYYY-MM`.
String monthOf(String key) => key.substring(0, 7);

/// The month [count] months after [month], both as `YYYY-MM`.
String addMonths(String month, int count) {
  final date = _utc('$month-01');
  return monthOf(dateKey(DateTime.utc(date.year, date.month + count)));
}

/// "December 2026" for `2026-12`.
String monthName(String month) =>
    '${_monthNames[int.parse(month.substring(5)) - 1]} '
    '${month.substring(0, 4)}';

int dayOfMonth(String key) => _utc(key).day;

int yearOf(String key) => _utc(key).year;

String greeting(int hour) {
  if (hour >= 5 && hour < 12) return 'Good morning';
  if (hour >= 12 && hour < 17) return 'Good afternoon';
  if (hour >= 17 && hour < 22) return 'Good evening';
  return 'Good night';
}

/// "Today", "Tomorrow", or "in 12 days".
String daysAheadText(int days) => switch (days) {
  0 => 'Today',
  1 => 'Tomorrow',
  _ => 'in $days days',
};

/// 5 -> "5d left", 0 -> "due today", -116 -> "116d overdue".
String deadlineLabel(int days) {
  if (days < 0) return '${-days}d overdue';
  if (days == 0) return 'due today';
  return '${days}d left';
}
