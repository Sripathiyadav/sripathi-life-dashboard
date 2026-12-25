import '../domain/catalogue/exams.dart';
import '../domain/catalogue/goal_ideas.dart';
import '../domain/models/app_data.dart';
import '../domain/models/content_item.dart';
import '../domain/models/day_log.dart';
import '../domain/models/day_mode.dart';
import '../domain/models/exam.dart';
import '../domain/models/goal.dart';
import '../domain/models/plan_event.dart';
import '../domain/models/project.dart';
import '../domain/models/weekly_review.dart';

typedef Json = Map<String, dynamic>;

/// Turns [AppData] into JSON and back.
///
/// The names and shapes are the ones the React version used, so its saved
/// progress and its backup files open here, and the other way round. Keep them
/// as they are. New here are only `done` in a plan, and `habitId` and
/// `countedOn` in a goal.
abstract final class AppDataCodec {
  static Json encode(AppData data) => {
    'totalXP': data.totalXp,
    'streak': data.streak,
    'lastActive': data.lastActive,
    'jokerDays': data.jokerDays,
    'dayData': {
      'mode': data.day.mode?.name,
      'checked': {for (final id in data.day.done) id: true},
    },
    'projects': data.projects.map((id, p) => MapEntry(id, _project(p))),
    'examSubjects': data.exams.map((id, e) => MapEntry(id, _exam(e))),
    'contentItems': [for (final item in data.contentItems) _content(item)],
    'weeklyReviews': [for (final r in data.weeklyReviews) _review(r)],
    'weekXPLog': data.weekXp,
    'events': [for (final event in data.events) _event(event)],
    'goals': [for (final goal in data.goals) _goal(goal)],
  };

  /// Reads the sections found in [json]. A section that is missing or damaged
  /// keeps its value from [fallback].
  static AppData decode(Json json, {required AppData fallback}) {
    T section<T>(String name, T Function(dynamic value) read, T other) {
      final value = json[name];
      if (value == null) return other;
      try {
        return read(value);
      } catch (_) {
        return other;
      }
    }

    return AppData(
      totalXp: section('totalXP', _int, fallback.totalXp),
      streak: section('streak', _int, fallback.streak),
      lastActive: section('lastActive', _day, fallback.lastActive),
      jokerDays: section(
        'jokerDays',
        (v) => [for (final day in v as List) _day(day)],
        fallback.jokerDays,
      ),
      day: section(
        'dayData',
        (v) => _readDay(v as Json, fallback.today),
        fallback.day,
      ),
      projects: section(
        'projects',
        (v) => _byId(v).map((id, p) => MapEntry(id, _readProject(p))),
        fallback.projects,
      ),
      exams: section(
        'examSubjects',
        (v) => _byId(v).map((id, e) => MapEntry(id, _readExam(e))),
        fallback.exams,
      ),
      contentItems: section(
        'contentItems',
        (v) => [for (final item in _maps(v)) _readContent(item)],
        fallback.contentItems,
      ),
      weeklyReviews: section(
        'weeklyReviews',
        (v) => [for (final review in _maps(v)) _readReview(review)],
        fallback.weeklyReviews,
      ),
      weekXp: section(
        'weekXPLog',
        (v) => (v as Json).map((week, xp) => MapEntry(week, _int(xp))),
        fallback.weekXp,
      ),
      events: section(
        'events',
        (v) => [for (final event in _maps(v)) _readEvent(event)],
        fallback.events,
      ),
      goals: section(
        'goals',
        (v) => [for (final goal in _maps(v)) _readGoal(goal)],
        fallback.goals,
      ),
    );
  }

  // --- One pair of methods per model -------------------------------------

  static DayLog _readDay(Json json, String date) => DayLog(
    date: date,
    mode: DayMode.values.asNameMap()[json['mode']],
    done: {
      for (final entry in ((json['checked'] ?? {}) as Map).entries)
        if (entry.value == true) entry.key as String,
    },
  );

  static Json _project(ProjectProgress p) => {
    if (p.percent != null) 'pct': p.percent,
    if (p.status != null) 'status': p.status!.label,
    if (p.deadline != null) 'deadline': p.deadline,
    if (p.nextAction.isNotEmpty) 'nextAction': p.nextAction,
    if (p.notes.isNotEmpty) 'notes': p.notes,
    if (p.lastUpdated != null) 'lastUpdated': p.lastUpdated,
  };

  static ProjectProgress _readProject(Json json) => ProjectProgress(
    percent: _numOrNull(json['pct'])?.round(),
    status: ProjectStatus.values
        .where((status) => status.label == json['status'])
        .firstOrNull,
    deadline: _dayOrNull(json['deadline']),
    nextAction: _text(json['nextAction']),
    notes: _text(json['notes']),
    lastUpdated: _filledDayOrNull(json['lastUpdated']),
  );

  static Json _exam(ExamEdits e) => {
    if (e.name != null) 'name': e.name,
    if (e.date != null) 'date': e.date,
    if (e.studyHours != null) 'studyHours': e.studyHours,
    if (e.targetHours != null) 'targetHours': e.targetHours,
    if (e.notes != null) 'notes': e.notes,
    if (e.done != null) 'done': e.done,
  };

  static ExamEdits _readExam(Json json) {
    final date = _dayOrNull(json['date']);
    final isOldSeason =
        date != null && date.isNotEmpty && date.compareTo(examSeasonStart) < 0;
    return ExamEdits(
      name: json['name'] as String?,
      date: isOldSeason ? null : date,
      studyHours: _numOrNull(json['studyHours']),
      targetHours: _numOrNull(json['targetHours']),
      notes: json['notes'] as String?,
      done: json['done'] as bool?,
    );
  }

  static Json _content(ContentItem item) => {
    'id': item.id,
    'title': item.title,
    'pillar': item.pillar,
    'format': item.format,
    'platform': item.platform,
    'status': item.status.label,
    'createdAt': item.createdAt,
  };

  static ContentItem _readContent(Json json) => ContentItem(
    id: _int(json['id']),
    title: _text(json['title']),
    pillar: _text(json['pillar']),
    format: _text(json['format']),
    platform: _text(json['platform']),
    status: ContentStatus.values.firstWhere(
      (status) => status.label == json['status'],
      orElse: () => ContentStatus.idea,
    ),
    createdAt: _text(json['createdAt']),
  );

  static Json _review(WeeklyReview r) => {
    'weekKey': r.weekKey,
    'actuals': r.actuals,
    'whatWorked': r.whatWorked,
    'whatBroke': r.whatBroke,
    'nextWeekPriority': r.nextWeekPriority,
    'theme': r.theme,
    'badge': r.badge,
    'xpEarned': r.xpEarned,
  };

  static WeeklyReview _readReview(Json json) => WeeklyReview(
    weekKey: _text(json['weekKey']),
    actuals: {
      for (final entry in ((json['actuals'] ?? {}) as Map).entries)
        entry.key as String: '${entry.value ?? ''}',
    },
    whatWorked: _text(json['whatWorked']),
    whatBroke: _text(json['whatBroke']),
    nextWeekPriority: _text(json['nextWeekPriority']),
    theme: _text(json['theme']),
    badge: _text(json['badge']),
    // Early reviews stored the XP as "autoXP".
    xpEarned: _int(json['xpEarned'] ?? json['autoXP'] ?? 0),
  );

  static Json _event(PlanEvent event) => {
    'id': event.id,
    'title': event.title,
    'date': event.date,
    'time': event.time,
    'repeat': event.repeat.toList(),
    if (event.done) 'done': true,
  };

  static PlanEvent _readEvent(Json json) => PlanEvent(
    id: _int(json['id']),
    title: _text(json['title']),
    date: _day(json['date']),
    time: _text(json['time']),
    repeat: {for (final day in (json['repeat'] ?? const []) as List) _int(day)},
    done: json['done'] == true,
  );

  static Json _goal(Goal goal) => {
    'id': goal.id,
    'title': goal.title,
    'target': goal.target,
    'unit': goal.unit,
    'why': goal.why,
    'current': goal.current,
    'habitId': goal.habitId ?? '', // empty: only counted by hand
    if (goal.countedOn.isNotEmpty) 'countedOn': goal.countedOn,
  };

  static Goal _readGoal(Json json) {
    final target = _numOrNull(json['target']) ?? 1;
    final title = _text(json['title']);
    // The React version had no habits in goals. Its goals that came from an
    // idea get the habit of that idea.
    final habitId = json.containsKey('habitId')
        ? _text(json['habitId'])
        : goalIdeas.where((i) => i.title == title).firstOrNull?.habitId ?? '';
    return Goal(
      id: _int(json['id']),
      title: title,
      target: target > 0 ? target : 1,
      unit: _text(json['unit']),
      why: _text(json['why']),
      current: _numOrNull(json['current']) ?? 0,
      habitId: habitId.isEmpty ? null : habitId,
      countedOn: _dayOrNull(json['countedOn']) ?? '',
    );
  }

  // --- Small readers -----------------------------------------------------

  static final _dayPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static int _int(dynamic value) => (value as num).round();

  static num? _numOrNull(dynamic value) => value is num ? value : null;

  static String _text(dynamic value) => value is String ? value : '';

  /// A day, or empty for "no date". Anything else counts as damaged.
  static String _day(dynamic value) {
    final text = value as String;
    if (text.isEmpty || _dayPattern.hasMatch(text)) return text;
    throw FormatException('Not a day', text);
  }

  static String? _dayOrNull(dynamic value) =>
      value is String && (value.isEmpty || _dayPattern.hasMatch(value))
      ? value
      : null;

  static String? _filledDayOrNull(dynamic value) =>
      _dayOrNull(value)?.isEmpty ?? true ? null : value as String;

  static Iterable<Json> _maps(dynamic value) =>
      (value as List).whereType<Json>();

  /// The oldest saves kept projects and exams as a list instead of by id.
  static Map<String, Json> _byId(dynamic value) {
    if (value is List) {
      return {
        for (final item in _maps(value))
          if (item['id'] is String) item['id'] as String: item,
      };
    }
    return {
      for (final entry in (value as Json).entries)
        if (entry.value is Json) entry.key: entry.value as Json,
    };
  }
}
