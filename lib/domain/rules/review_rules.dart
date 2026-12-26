import '../models/day_log.dart';
import '../models/job_application.dart';
import '../models/weekly_review.dart';

/// What the week adds up to for [target]: the ticked habits, and for the
/// applications also the ones sent on the Jobs page.
num countedFor(
  WeeklyTarget target,
  List<DayLog> week,
  List<JobApplication> jobs,
) {
  num sum = 0;
  for (final day in week) {
    for (final habitId in day.done) {
      sum += target.countedBy[habitId] ?? 0;
    }
    if (target.countsApplications) {
      sum += jobs.where((job) => job.appliedOn == day.date).length;
    }
  }
  return sum;
}

/// "3" instead of "3.0", but "4.5" stays.
String numberText(num value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';
