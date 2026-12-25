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

/// "Friday, 25 December"
String longDate(String key) =>
    '${_weekdayLongNames[weekdayOf(key)]}, ${dayOfMonth(key)} '
    '${_monthNames[_utc(key).month - 1]}';

/// "25 Dec"
String shortDate(String key) =>
    '${dayOfMonth(key)} ${_monthNames[_utc(key).month - 1].substring(0, 3)}';

int dayOfMonth(String key) => _utc(key).day;

int yearOf(String key) => _utc(key).year;

String greeting(int hour) {
  if (hour >= 5 && hour < 12) return 'Good morning';
  if (hour >= 12 && hour < 18) return 'Good afternoon';
  return 'Good evening';
}

/// 5 -> "5d left", 0 -> "due today", -116 -> "116d overdue".
String deadlineLabel(int days) {
  if (days < 0) return '${-days}d overdue';
  if (days == 0) return 'due today';
  return '${days}d left';
}
