import 'appearance.dart';
import 'content_item.dart';
import 'daily_todo.dart';
import 'day_log.dart';
import 'day_mode.dart';
import 'exam.dart';
import 'extra_todo.dart';
import 'goal.dart';
import 'job_application.dart';
import 'journal_entry.dart';
import 'money.dart';
import 'phone_event.dart';
import 'plan_event.dart';
import 'project.dart';
import 'reminder.dart';
import 'skip_passes.dart';
import 'uni_application.dart';
import 'weekly_review.dart';
import 'what_if.dart';
import 'work_day.dart';

/// Everything the app saves. It never changes in place: every action makes a
/// new copy with [copyWith].
class AppData {
  const AppData({
    required this.day,
    this.totalXp = 0,
    this.streak = 0,
    this.lastActive = '',
    this.lastMode,
    this.frozenDays = const [],
    this.skipPasses = const SkipPasses(),
    this.weekXp = const {},
    this.projects = const {},
    this.exams = const {},
    this.contentItems = const [],
    this.weeklyReviews = const [],
    this.events = const [],
    this.phoneEvents = const [],
    this.workDays = const [],
    this.extras = const [],
    this.dailies = const [],
    this.goals = const [],
    this.whatIfs = const [],
    this.money = const Money(),
    this.jobs = const [],
    this.unis = const [],
    this.journal = const [],
    this.reminder = const Reminder(),
    this.appearance = Appearance.automatic,
  });

  /// Today's mode and ticked habits.
  final DayLog day;
  final int totalXp;
  final int streak;

  /// The last day that counted for the streak, or empty.
  final String lastActive;

  /// The mode picked last. A new day starts with it.
  final DayMode? lastMode;

  /// Missed days that a freeze day covered.
  final List<String> frozenDays;
  final SkipPasses skipPasses;

  /// XP earned per week, by the Monday of the week.
  final Map<String, int> weekXp;

  /// Your edits, by project id.
  final Map<String, ProjectProgress> projects;

  /// Your edits, by exam id.
  final Map<String, ExamEdits> exams;
  final List<ContentItem> contentItems;
  final List<WeeklyReview> weeklyReviews;
  final List<PlanEvent> events;

  /// What the calendar of the iPhone had last.
  final List<PhoneEvent> phoneEvents;

  /// The days you worked, the oldest first.
  final List<WorkDay> workDays;

  /// The extra to-dos, the oldest first, also the ones done on earlier days.
  final List<ExtraTodo> extras;

  /// Your own to-dos of every day, the oldest first.
  final List<DailyTodo> dailies;
  final List<Goal> goals;

  /// The parked questions, in the order they were added.
  final List<WhatIf> whatIfs;
  final Money money;
  final List<JobApplication> jobs;
  final List<UniApplication> unis;

  /// One entry per day, the oldest first.
  final List<JournalEntry> journal;
  final Reminder reminder;
  final Appearance appearance;

  /// Today as `YYYY-MM-DD`.
  String get today => day.date;

  AppData copyWith({
    DayLog? day,
    int? totalXp,
    int? streak,
    String? lastActive,
    DayMode? lastMode,
    List<String>? frozenDays,
    SkipPasses? skipPasses,
    Map<String, int>? weekXp,
    Map<String, ProjectProgress>? projects,
    Map<String, ExamEdits>? exams,
    List<ContentItem>? contentItems,
    List<WeeklyReview>? weeklyReviews,
    List<PlanEvent>? events,
    List<PhoneEvent>? phoneEvents,
    List<WorkDay>? workDays,
    List<ExtraTodo>? extras,
    List<DailyTodo>? dailies,
    List<Goal>? goals,
    List<WhatIf>? whatIfs,
    Money? money,
    List<JobApplication>? jobs,
    List<UniApplication>? unis,
    List<JournalEntry>? journal,
    Reminder? reminder,
    Appearance? appearance,
  }) => AppData(
    day: day ?? this.day,
    totalXp: totalXp ?? this.totalXp,
    streak: streak ?? this.streak,
    lastActive: lastActive ?? this.lastActive,
    lastMode: lastMode ?? this.lastMode,
    frozenDays: frozenDays ?? this.frozenDays,
    skipPasses: skipPasses ?? this.skipPasses,
    weekXp: weekXp ?? this.weekXp,
    projects: projects ?? this.projects,
    exams: exams ?? this.exams,
    contentItems: contentItems ?? this.contentItems,
    weeklyReviews: weeklyReviews ?? this.weeklyReviews,
    events: events ?? this.events,
    phoneEvents: phoneEvents ?? this.phoneEvents,
    workDays: workDays ?? this.workDays,
    extras: extras ?? this.extras,
    dailies: dailies ?? this.dailies,
    goals: goals ?? this.goals,
    whatIfs: whatIfs ?? this.whatIfs,
    money: money ?? this.money,
    jobs: jobs ?? this.jobs,
    unis: unis ?? this.unis,
    journal: journal ?? this.journal,
    reminder: reminder ?? this.reminder,
    appearance: appearance ?? this.appearance,
  );
}
