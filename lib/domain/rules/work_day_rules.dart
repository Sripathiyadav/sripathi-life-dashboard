import 'dart:math' as math;

import '../models/app_data.dart';
import '../models/work_day.dart';

/// Full days a student visa allows per year, § 16b (3) AufenthG. A half day,
/// with up to 4 hours of work, counts as 0.5.
const workDaysPerYear = 140;

/// The month the year starts in. The immigration offices count from January to
/// December. For a year from April to March this would be 4.
const workYearStartMonth = 1;

/// The work day on [date], or null.
WorkDay? workDayOn(AppData data, String date) =>
    data.workDays.where((day) => day.date == date).firstOrNull;

/// Marks [date] as a work day, or as a half one. Marking it again changes it.
AppData markWorkDay(AppData data, String date, {bool isHalf = false}) =>
    data.copyWith(
      workDays: [
        for (final day in data.workDays)
          if (day.date != date) day,
        WorkDay(date: date, isHalf: isHalf),
      ]..sort((a, b) => a.date.compareTo(b.date)),
    );

/// Only takes [date] away; all other days stay.
AppData removeWorkDay(AppData data, String date) => data.copyWith(
  workDays: [
    for (final day in data.workDays)
      if (day.date != date) day,
  ],
);

/// The year that [day], or the month `YYYY-MM`, counts for.
int workYearOf(String day) {
  final year = int.parse(day.substring(0, 4));
  return int.parse(day.substring(5, 7)) >= workYearStartMonth ? year : year - 1;
}

/// The work days of one year.
class WorkYear {
  WorkYear(this.year, List<WorkDay> all)
    : days = [
        for (final day in all)
          if (workYearOf(day.date) == year) day,
      ];

  final int year;
  final List<WorkDay> days;

  String get name =>
      workYearStartMonth == 1 ? '$year' : '$year/${(year + 1) % 100}';

  double get used => days.fold(0, (sum, day) => sum + day.days);

  /// Never below 0, see [over].
  double get left => math.max(0, workDaysPerYear - used);
  double get over => math.max(0, used - workDaysPerYear);

  /// `YYYY-MM` -> days worked, for the months that have any.
  Map<String, double> get byMonth {
    final months = <String, double>{};
    for (final day in days) {
      final month = day.date.substring(0, 7);
      months[month] = (months[month] ?? 0) + day.days;
    }
    return months;
  }
}

/// "12" or "12.5".
String workDaysText(double days) =>
    days == days.roundToDouble() ? '${days.round()}' : days.toStringAsFixed(1);
