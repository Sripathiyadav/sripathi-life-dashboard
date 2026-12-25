import '../catalogue/connections.dart';
import '../catalogue/habits.dart';
import '../catalogue/money_categories.dart';
import '../models/app_data.dart';
import '../models/connection.dart';
import 'calendar_rules.dart';
import 'exam_rules.dart';
import 'money_rules.dart';
import 'project_rules.dart';

/// More than this many things of one area would only clutter the globe.
const maxNodesPerArea = 8;

/// How everything you entered hangs together. Finished things are left out.
LifeGraph connectionsOf(AppData data) {
  final nodes = [
    for (final area in LifeArea.values)
      LifeNode(id: area.name, label: area.label, area: area, isArea: true),
  ];
  final links = <LifeLink>[];
  final ids = {for (final node in nodes) node.id};
  final count = <LifeArea, int>{};

  /// Adds a thing and links it to its area. False when the area is full.
  bool add(LifeArea area, String id, String label) {
    if ((count[area] ?? 0) >= maxNodesPerArea || !ids.add(id)) return false;
    count[area] = (count[area] ?? 0) + 1;
    nodes.add(LifeNode(id: id, label: label, area: area));
    links.add(LifeLink(id, area.name, isMember: true));
    return true;
  }

  void link(String from, String to) {
    final isKnown = ids.contains(from) && ids.contains(to);
    final isNew = !links.any((l) => l.touches(from) && l.touches(to));
    if (isKnown && isNew) links.add(LifeLink(from, to));
  }

  // Names that a goal or a plan can mention, by node.
  final names = <String, String>{};
  void linkMentions(String id, String text) {
    for (final MapEntry(key: other, value: name) in names.entries) {
      if (mentions(text, name)) link(id, other);
    }
  }

  void linkDate(String id, String date) {
    if (date.compareTo(data.today) >= 0) link(id, LifeArea.plans.name);
  }

  for (final exam in examsOf(data)) {
    final id = 'exam:${exam.id}';
    if (exam.done || !add(LifeArea.exams, id, exam.name)) continue;
    names[id] = exam.name;
    linkDate(id, exam.date);
  }
  for (final project in projectsOf(data)) {
    final id = 'project:${project.info.id}';
    if (project.status.isParked) continue;
    if (!add(LifeArea.projects, id, project.name)) continue;
    names[id] = project.name;
    linkDate(id, project.deadline);
  }
  for (final job in data.jobs) {
    final id = 'job:${job.id}';
    if (job.status.isClosed || !add(LifeArea.jobs, id, job.company)) continue;
    names[id] = job.company;
    link(id, 'project:$jobsProjectId');
    linkDate(id, job.interviewDate);
  }
  for (final uni in data.unis) {
    final id = 'uni:${uni.id}';
    if (uni.status.isDecided || !add(LifeArea.uni, id, uni.university)) {
      continue;
    }
    names[id] = uni.university;
    linkDate(id, uni.deadline);
  }
  for (final habit in habits) {
    final id = 'habit:${habit.id}';
    // "ITSM — 45 min" is too long for the globe.
    final label = habit.label.split(' — ').first;
    if (!add(LifeArea.habits, id, label)) continue;
    link(id, 'exam:${examOfHabit[habit.id]}');
    link(id, 'project:${projectOfHabit[habit.id]}');
  }
  for (final goal in data.goals) {
    final id = 'goal:${goal.id}';
    if (goal.isReached || !add(LifeArea.goals, id, goal.title)) continue;
    link(id, 'habit:${goal.habitId}');
    linkMentions(id, goal.title);
  }
  for (final item in upcomingOf(data)) {
    final plan = item.plan;
    if (plan == null) continue;
    final id = 'plan:${plan.id}';
    if (add(LifeArea.plans, id, plan.title)) linkMentions(id, plan.title);
  }

  final money = data.money;
  if (money.loan.left > 0) {
    add(LifeArea.money, 'money:loan', 'Loan');
    linkDate('money:loan', money.loan.repaymentStart);
  }
  final used = {for (final entry in money.entries) entry.category};
  for (final category in moneyCategories) {
    if (!used.contains(category.id)) continue;
    // Without the emoji in front.
    final label = category.label.substring(category.label.indexOf(' ') + 1);
    add(LifeArea.money, 'money:${category.id}', label);
  }
  link('money:$jobMoneyCategoryId', LifeArea.jobs.name);
  link('money:$uniMoneyCategoryId', LifeArea.uni.name);
  final owing = debtsOf(money).where((person) => !person.isSettled);
  if (owing.isNotEmpty) {
    add(LifeArea.money, 'money:owed', 'Owed to you');
  }
  return LifeGraph(nodes, links);
}

/// True when [text] contains [name], or the first word of it when that is long
/// enough to tell which one is meant: "German class" is about "German A2/B2".
bool mentions(String text, String name) {
  final words = name.trim().toLowerCase().split(RegExp(r'\s+'));
  final first = words.first;
  final lower = text.toLowerCase();
  bool has(String part) => RegExp(
    '(?<![\\p{L}\\p{N}])${RegExp.escape(part)}(?![\\p{L}\\p{N}])',
    unicode: true,
  ).hasMatch(lower);
  return first.isNotEmpty &&
      (has(words.join(' ')) ||
          (first.length >= 5 &&
              !commonNameWords.contains(first) &&
              has(first)));
}
