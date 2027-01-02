import '../domain/catalogue/exams.dart';
import '../domain/catalogue/goal_ideas.dart';
import '../domain/catalogue/habits.dart';
import '../domain/models/app_data.dart';
import '../domain/models/appearance.dart';
import '../domain/models/content_item.dart';
import '../domain/models/daily_todo.dart';
import '../domain/models/day_log.dart';
import '../domain/models/day_mode.dart';
import '../domain/models/exam.dart';
import '../domain/models/extra_todo.dart';
import '../domain/models/goal.dart';
import '../domain/models/job_application.dart';
import '../domain/models/journal_entry.dart';
import '../domain/models/money.dart';
import '../domain/models/phone_event.dart';
import '../domain/models/plan_event.dart';
import '../domain/models/project.dart';
import '../domain/models/reminder.dart';
import '../domain/models/skip_passes.dart';
import '../domain/models/uni_application.dart';
import '../domain/models/weekly_review.dart';
import '../domain/models/what_if.dart';
import '../domain/models/work_day.dart';
import '../domain/rules/streak_rules.dart';

typedef Json = Map<String, dynamic>;

/// Turns [AppData] into JSON and back.
///
/// The names and shapes are the ones the React version used, so its saved
/// progress and its backup files still open here. Keep them as they are: new
/// things get a new name, and old data without that name must still open.
abstract final class AppDataCodec {
  static Json encode(AppData data) => {
    'totalXP': data.totalXp,
    'streak': data.streak,
    'lastActive': data.lastActive,
    'jokerDays': data.frozenDays,
    'skipPasses': {'left': data.skipPasses.left, 'days': data.skipPasses.days},
    'lastMode': data.lastMode?.name,
    'dayData': {
      'mode': data.day.mode?.name,
      'checked': {for (final id in data.day.done) id: true},
      if (data.day.mainTask.isNotEmpty) 'mainTask': data.day.mainTask,
      if (data.day.mainTaskDone) 'mainTaskDone': true,
    },
    'projects': data.projects.map((id, p) => MapEntry(id, _project(p))),
    'examSubjects': data.exams.map((id, e) => MapEntry(id, _exam(e))),
    'contentItems': [for (final item in data.contentItems) _content(item)],
    'weeklyReviews': [for (final r in data.weeklyReviews) _review(r)],
    'weekXPLog': data.weekXp,
    'events': [for (final event in data.events) _event(event)],
    'workDays': [for (final day in data.workDays) _workDay(day)],
    'extras': [for (final extra in data.extras) _extra(extra)],
    'phoneEvents': [for (final e in data.phoneEvents) phoneEventJson(e)],
    'dailies': [for (final daily in data.dailies) _daily(daily)],
    'goals': [for (final goal in data.goals) _goal(goal)],
    'whatIfs': [for (final question in data.whatIfs) _whatIf(question)],
    'loan': _loan(data.money.loan),
    'rent': data.money.rent,
    'moneyEntries': [for (final e in data.money.entries) _entry(e)],
    'moneyShares': [for (final s in data.money.shares) _share(s)],
    'jobs': [for (final job in data.jobs) _job(job)],
    'unis': [for (final uni in data.unis) _uni(uni)],
    'journal': [for (final entry in data.journal) _journal(entry)],
    'reminder': _reminder(data.reminder),
    'appearance': data.appearance.name,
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

    final streak = section('streak', _int, fallback.streak);
    return AppData(
      totalXp: section('totalXP', _int, fallback.totalXp),
      streak: streak,
      lastActive: section('lastActive', _day, fallback.lastActive),
      lastMode: section('lastMode', _mode, fallback.lastMode),
      frozenDays: section(
        'jokerDays',
        (v) => [for (final day in v as List) _day(day)],
        fallback.frozenDays,
      ),
      skipPasses: section(
        'skipPasses',
        (v) => SkipPasses(left: _int(v['left']), days: _int(v['days'])),
        // A streak from before there were passes is already on its way to one.
        json.containsKey('streak')
            ? SkipPasses(days: streak % daysPerSkipPass)
            : fallback.skipPasses,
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
      phoneEvents: section(
        'phoneEvents',
        (v) => [for (final event in v as List) readPhoneEvent(event)],
        fallback.phoneEvents,
      ),
      workDays: section(
        'workDays',
        // By date, so that no date counts twice.
        (v) =>
            {for (final day in _maps(v).map(_readWorkDay)) day.date: day}.values
                .toList()
              ..sort((a, b) => a.date.compareTo(b.date)),
        fallback.workDays,
      ),
      extras: section(
        'extras',
        // By age, so that both devices show the same order.
        (v) =>
            [for (final extra in _maps(v)) _readExtra(extra)]
              ..sort((a, b) => a.id.compareTo(b.id)),
        fallback.extras,
      ),
      dailies: section(
        'dailies',
        (v) =>
            [for (final daily in _maps(v)) _readDaily(daily)]
              ..sort((a, b) => a.id.compareTo(b.id)),
        fallback.dailies,
      ),
      goals: section(
        'goals',
        (v) => [for (final goal in _maps(v)) _readGoal(goal)],
        fallback.goals,
      ),
      whatIfs: section(
        'whatIfs',
        (v) => [for (final question in _maps(v)) _readWhatIf(question)],
        fallback.whatIfs,
      ),
      money: Money(
        loan: section('loan', (v) => _readLoan(v as Json), fallback.money.loan),
        rent: section('rent', _positive, fallback.money.rent),
        entries: section(
          'moneyEntries',
          (v) => [for (final entry in _maps(v)) _readEntry(entry)],
          fallback.money.entries,
        ),
        shares: section(
          'moneyShares',
          (v) => [for (final share in _maps(v)) _readShare(share)],
          fallback.money.shares,
        ),
      ),
      jobs: section(
        'jobs',
        (v) => [for (final job in _maps(v)) _readJob(job)],
        fallback.jobs,
      ),
      unis: section(
        'unis',
        (v) => [for (final uni in _maps(v)) _readUni(uni)],
        fallback.unis,
      ),
      journal: section(
        'journal',
        // By date, so that a day has one entry.
        (v) =>
            {for (final entry in _maps(v).map(_readJournal)) entry.date: entry}
                .values
                .toList()
              ..sort((a, b) => a.date.compareTo(b.date)),
        fallback.journal,
      ),
      appearance: section(
        'appearance',
        (v) => Appearance.values.asNameMap()[v] ?? fallback.appearance,
        fallback.appearance,
      ),
      reminder: section(
        'reminder',
        (v) => _readReminder(v as Json),
        fallback.reminder,
      ),
    );
  }

  // --- One pair of methods per model -------------------------------------

  static DayLog _readDay(Json json, String date) => DayLog(
    date: date,
    mode: _mode(json['mode']),
    done: {
      for (final entry in ((json['checked'] ?? {}) as Map).entries)
        if (entry.value == true) entry.key as String,
    },
    mainTask: _text(json['mainTask']),
    mainTaskDone: json['mainTaskDone'] == true,
  );

  static DayMode? _mode(dynamic name) => DayMode.values.asNameMap()[name];

  static Json _project(ProjectProgress p) => {
    if (p.name != null) 'name': p.name,
    if (p.percent != null) 'pct': p.percent,
    if (p.status != null) 'status': p.status!.saved,
    if (p.deadline != null) 'deadline': p.deadline,
    if (p.nextAction.isNotEmpty) 'nextAction': p.nextAction,
    if (p.notes.isNotEmpty) 'notes': p.notes,
    if (p.lastUpdated != null) 'lastUpdated': p.lastUpdated,
  };

  // Not "label": the oldest saves kept the old listed names under that.
  static ProjectProgress _readProject(Json json) => ProjectProgress(
    name: json['name'] as String?,
    percent: _numOrNull(json['pct'])?.round(),
    status: ProjectStatus.values
        .where((status) => status.saved == json['status'])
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
    // "Exam 1" is a name nobody typed, and its empty date is not one that was
    // cleared. Both make way for the ones in the list of exams.
    final name = json['name'] as String?;
    final isPlaceholder = name != null && _placeholderExam.hasMatch(name);
    final isUnset = isPlaceholder && (date ?? '').isEmpty;
    return ExamEdits(
      name: isPlaceholder ? null : name,
      date: isOldSeason || isUnset ? null : date,
      studyHours: _numOrNull(json['studyHours']),
      targetHours: _numOrNull(json['targetHours']),
      notes: json['notes'] as String?,
      done: json['done'] as bool?,
    );
  }

  static final _placeholderExam = RegExp(
    r'^\s*(exam|subject)?\s*\d*\s*$',
    caseSensitive: false,
  );

  static Json _content(ContentItem item) => {
    'id': item.id,
    'title': item.title,
    'pillar': item.pillar,
    'format': item.format,
    'platform': item.platform,
    'status': item.status.saved,
    'createdAt': item.createdAt,
    if (item.script.isNotEmpty) 'script': item.script,
  };

  static ContentItem _readContent(Json json) => ContentItem(
    id: _int(json['id']),
    title: _text(json['title']),
    pillar: _text(json['pillar']),
    format: _text(json['format']),
    platform: _text(json['platform']),
    status: ContentStatus.values.firstWhere(
      (status) => status.saved == json['status'],
      orElse: () => ContentStatus.idea,
    ),
    createdAt: _text(json['createdAt']),
    script: _text(json['script']),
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

  // "half" is always there, so that after two devices the newer choice wins.
  static Json _workDay(WorkDay day) => {'id': day.date, 'half': day.isHalf};

  static WorkDay _readWorkDay(Json json) => WorkDay(
    date: _filledDayOrNull(json['id'])!,
    isHalf: json['half'] == true,
  );

  // "doneOn" is always there, so that after two devices the newer choice wins.
  static Json _extra(ExtraTodo extra) => {
    'id': extra.id,
    'text': extra.text,
    'doneOn': extra.doneOn,
  };

  static ExtraTodo _readExtra(Json json) => ExtraTodo(
    id: _int(json['id']),
    text: _text(json['text']),
    doneOn: _dayOrNull(json['doneOn']) ?? '',
  );

  static Json phoneEventJson(PhoneEvent event) => {
    'title': event.title,
    'date': event.date,
    'until': event.until,
    'time': event.time,
  };

  static PhoneEvent readPhoneEvent(Json json) => PhoneEvent(
    title: _text(json['title']),
    date: _day(json['date']),
    until: _text(json['until']),
    time: _text(json['time']),
  );

  static Json _daily(DailyTodo daily) => {'id': daily.id, 'text': daily.text};

  static DailyTodo _readDaily(Json json) =>
      DailyTodo(id: _int(json['id']), text: _text(json['text']));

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
      habitId: habitId.isEmpty ? null : replacedHabits[habitId] ?? habitId,
      countedOn: _dayOrNull(json['countedOn']) ?? '',
    );
  }

  static Json _whatIf(WhatIf question) => {
    'id': question.id,
    if (question.parentId != null) 'parentId': question.parentId,
    'text': question.text,
    if (question.settled) 'settled': true,
  };

  static WhatIf _readWhatIf(Json json) => WhatIf(
    id: _int(json['id']),
    parentId: _numOrNull(json['parentId'])?.round(),
    text: _text(json['text']),
    settled: json['settled'] == true,
  );

  static Json _loan(Loan loan) => {
    'total': loan.total,
    'paid': loan.paid,
    'repaymentStart': loan.repaymentStart,
  };

  static Loan _readLoan(Json json) => Loan(
    total: _positive(json['total']),
    paid: _positive(json['paid']),
    repaymentStart: _dayOrNull(json['repaymentStart']) ?? '',
  );

  static Json _entry(MoneyEntry entry) => {
    'id': entry.id,
    'date': entry.date,
    'category': entry.category,
    'amount': entry.amount,
    if (entry.place.isNotEmpty) 'place': entry.place,
    if (entry.note.isNotEmpty) 'note': entry.note,
  };

  static MoneyEntry _readEntry(Json json) => MoneyEntry(
    id: _int(json['id']),
    date: _filledDayOrNull(json['date'])!,
    category: _text(json['category']),
    amount: _positive(json['amount']),
    place: _text(json['place']),
    note: _text(json['note']),
  );

  static Json _share(MoneyShare share) => {
    'id': share.id,
    'entryId': share.entryId,
    'person': share.person,
    'amount': share.amount,
    'paidBack': share.paidBack,
  };

  static MoneyShare _readShare(Json json) => MoneyShare(
    id: _int(json['id']),
    entryId: _int(json['entryId']),
    person: _text(json['person']),
    amount: _positive(json['amount']),
    paidBack: _positive(json['paidBack']),
  );

  static Json _job(JobApplication job) => {
    'id': job.id,
    'company': job.company,
    'role': job.role,
    'kind': job.kind.name,
    'status': job.status.name,
    'appliedOn': job.appliedOn,
    'interviewDate': job.interviewDate,
    'link': job.link,
    'notes': job.notes,
    'prepDone': job.prepDone.toList(),
  };

  static JobApplication _readJob(Json json) => JobApplication(
    id: _int(json['id']),
    company: _text(json['company']),
    role: _text(json['role']),
    kind: JobKind.values.asNameMap()[json['kind']] ?? JobKind.werkstudent,
    status: JobStatus.values.asNameMap()[json['status']] ?? JobStatus.saved,
    appliedOn: _dayOrNull(json['appliedOn']) ?? '',
    interviewDate: _dayOrNull(json['interviewDate']) ?? '',
    link: _text(json['link']),
    notes: _text(json['notes']),
    prepDone: {for (final id in (json['prepDone'] ?? const []) as List) '$id'},
  );

  static Json _uni(UniApplication uni) => {
    'id': uni.id,
    'university': uni.university,
    'program': uni.program,
    'deadline': uni.deadline,
    'status': uni.status.name,
    'uniAssist': uni.uniAssist.name,
    'requirements': uni.requirements,
    'link': uni.link,
    'notes': uni.notes,
  };

  static UniApplication _readUni(Json json) => UniApplication(
    id: _int(json['id']),
    university: _text(json['university']),
    program: _text(json['program']),
    deadline: _dayOrNull(json['deadline']) ?? '',
    status: UniStatus.values.asNameMap()[json['status']] ?? UniStatus.planning,
    uniAssist:
        UniAssistStatus.values.asNameMap()[json['uniAssist']] ??
        UniAssistStatus.notSent,
    requirements: _text(json['requirements']),
    link: _text(json['link']),
    notes: _text(json['notes']),
  );

  static Json _journal(JournalEntry entry) => {
    'id': entry.date,
    'text': entry.text,
  };

  static JournalEntry _readJournal(Json json) => JournalEntry(
    date: _filledDayOrNull(json['id'])!,
    text: _text(json['text']),
  );

  static Json _reminder(Reminder reminder) => {
    'isOn': reminder.isOn,
    'time': reminder.time,
    'lastShown': reminder.lastShown,
  };

  static Reminder _readReminder(Json json) => Reminder(
    isOn: json['isOn'] == true,
    time: _timePattern.hasMatch(_text(json['time']))
        ? json['time'] as String
        : const Reminder().time,
    lastShown: _dayOrNull(json['lastShown']) ?? '',
  );

  // --- Small readers -----------------------------------------------------

  static final _timePattern = RegExp(r'^\d{2}:\d{2}$');

  static final _dayPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static int _int(dynamic value) => (value as num).round();

  static num? _numOrNull(dynamic value) => value is num ? value : null;

  /// An amount of money. Anything that is not one counts as 0.
  static num _positive(dynamic value) => value is num && value > 0 ? value : 0;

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
