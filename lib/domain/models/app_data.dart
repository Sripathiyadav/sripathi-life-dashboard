import 'content_item.dart';
import 'day_log.dart';
import 'exam.dart';
import 'goal.dart';
import 'plan_event.dart';
import 'project.dart';
import 'weekly_review.dart';

/// Everything the app saves. It never changes in place: every action makes a
/// new copy with [copyWith].
class AppData {
  const AppData({
    required this.day,
    this.totalXp = 0,
    this.streak = 0,
    this.lastActive = '',
    this.jokerDays = const [],
    this.weekXp = const {},
    this.projects = const {},
    this.exams = const {},
    this.contentItems = const [],
    this.weeklyReviews = const [],
    this.events = const [],
    this.goals = const [],
  });

  /// Today's mode and ticked habits.
  final DayLog day;
  final int totalXp;
  final int streak;

  /// The last day a mode was picked, or empty.
  final String lastActive;

  /// Missed days that a joker covered.
  final List<String> jokerDays;

  /// XP earned per week, by the Monday of the week.
  final Map<String, int> weekXp;

  /// Your edits, by project id.
  final Map<String, ProjectProgress> projects;

  /// Your edits, by exam id.
  final Map<String, ExamEdits> exams;
  final List<ContentItem> contentItems;
  final List<WeeklyReview> weeklyReviews;
  final List<PlanEvent> events;
  final List<Goal> goals;

  /// Today as `YYYY-MM-DD`.
  String get today => day.date;

  AppData copyWith({
    DayLog? day,
    int? totalXp,
    int? streak,
    String? lastActive,
    List<String>? jokerDays,
    Map<String, int>? weekXp,
    Map<String, ProjectProgress>? projects,
    Map<String, ExamEdits>? exams,
    List<ContentItem>? contentItems,
    List<WeeklyReview>? weeklyReviews,
    List<PlanEvent>? events,
    List<Goal>? goals,
  }) => AppData(
    day: day ?? this.day,
    totalXp: totalXp ?? this.totalXp,
    streak: streak ?? this.streak,
    lastActive: lastActive ?? this.lastActive,
    jokerDays: jokerDays ?? this.jokerDays,
    weekXp: weekXp ?? this.weekXp,
    projects: projects ?? this.projects,
    exams: exams ?? this.exams,
    contentItems: contentItems ?? this.contentItems,
    weeklyReviews: weeklyReviews ?? this.weeklyReviews,
    events: events ?? this.events,
    goals: goals ?? this.goals,
  );
}
