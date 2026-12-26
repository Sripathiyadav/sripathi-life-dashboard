import '../catalogue/connections.dart';
import '../catalogue/habits.dart';
import '../catalogue/money_categories.dart';
import '../models/app_data.dart';
import '../models/connection.dart';
import '../models/content_item.dart';
import '../models/money.dart';
import '../models/plan_event.dart';
import 'calendar_rules.dart';
import 'exam_rules.dart';
import 'money_rules.dart';
import 'project_rules.dart';
import 'uni_rules.dart';

/// More than this many items of one kind would only clutter the graph.
const maxNodesPerKind = 14;

/// Every item you entered, and how they hang together. Finished ones are left
/// out, and so are everyday habits: only one that counts a goal is shown.
///
/// Two items are linked when
/// - a habit counts a goal, or works towards an exam or a project,
/// - a goal, plan, question, piece of content or expense mentions the name of
///   an exam, project, company or university,
/// - a job application or a piece of content belongs to its project,
/// - a person owes you for an expense,
/// - a "What if" question grew out of another one.
/// Whatever belongs to no other item is linked to the centre, so that nothing
/// floats on its own.
LifeGraph connectionsOf(AppData data) {
  final nodes = <String, LifeNode>{};
  final links = <LifeLink>[];

  /// The id of the new node, or null when there are enough of its kind.
  String? add(LifeKind kind, Object key, String label) {
    if (nodes.values.where((n) => n.kind == kind).length >= maxNodesPerKind) {
      return null;
    }
    final node = LifeNode(kind: kind, key: '$key', label: label);
    nodes[node.id] = node;
    return node.id;
  }

  /// Links two nodes, if both are there and not linked yet.
  void link(String from, String to) {
    final isKnown = nodes.containsKey(from) && nodes.containsKey(to);
    final isNew = !links.any((l) => l.touches(from) && l.touches(to));
    if (isKnown && isNew && from != to) links.add(LifeLink(from, to));
  }

  final center = add(LifeKind.center, 'me', centerName)!;

  // Names that other items can mention, by node.
  final names = <String, String>{};
  void linkMentions(String id, String text) {
    for (final MapEntry(key: other, value: name) in names.entries) {
      if (mentions(text, name)) link(id, other);
    }
  }

  for (final exam in examsOf(data)) {
    if (exam.done) continue;
    final id = add(LifeKind.exam, exam.id, exam.name);
    if (id != null) names[id] = exam.name;
  }
  for (final project in projectsOf(data)) {
    if (project.status.isParked) continue;
    final id = add(LifeKind.project, project.info.id, project.name);
    if (id != null) names[id] = project.name;
  }
  for (final job in data.jobs) {
    if (job.status.isClosed) continue;
    final id = add(LifeKind.job, job.id, job.company);
    if (id == null) continue;
    names[id] = job.company;
    link(id, 'project:$jobsProjectId');
  }
  for (final uni in data.unis) {
    if (uni.status.isDecided) continue;
    final id = add(LifeKind.uni, uni.id, uniTitle(uni, data.unis));
    if (id != null) names[id] = uni.university;
  }
  final openGoals = [
    for (final goal in data.goals)
      if (!goal.isReached) goal,
  ];
  for (final habit in habits) {
    if (!openGoals.any((goal) => goal.habitId == habit.id)) continue;
    // "ITSM — 45 min" is too long for the graph.
    final id = add(LifeKind.habit, habit.id, habit.label.split(' — ').first);
    if (id == null) continue;
    link(id, 'exam:${examOfHabit[habit.id]}');
    link(id, 'project:${projectOfHabit[habit.id]}');
  }
  for (final goal in openGoals) {
    final id = add(LifeKind.goal, goal.id, goal.title);
    if (id == null) continue;
    link('habit:${goal.habitId}', id);
    linkMentions(id, goal.title);
  }
  for (final UpcomingItem(:plan) in upcomingOf(data)) {
    if (plan == null) continue;
    final id = add(LifeKind.plan, plan.id, plan.title);
    if (id != null) linkMentions(id, plan.title);
  }
  for (final item in data.contentItems) {
    if (item.status == ContentStatus.posted) continue;
    final id = add(LifeKind.content, item.id, item.title);
    if (id == null) continue;
    link(id, 'project:$contentProjectId');
    linkMentions(id, item.title);
  }
  for (final question in data.whatIfs) {
    if (question.settled) continue;
    final id = add(LifeKind.whatIf, question.id, question.text);
    if (id != null) linkMentions(id, question.text);
  }
  for (final question in data.whatIfs) {
    link('whatIf:${question.id}', 'whatIf:${question.parentId}');
  }
  _addMoney(data.money, add, link, linkMentions);

  // What nothing leads on from hangs on the centre.
  for (final id in nodes.keys) {
    if (!links.any((link) => link.from == id)) link(id, center);
  }
  return LifeGraph([...nodes.values], links);
}

/// The node of the rent and of the loan.
const rentNodeKey = 'rent';
const loanNodeKey = 'loan';

/// Several entries with the same name are one node, with the id of the latest.
void _addMoney(
  Money money,
  String? Function(LifeKind kind, Object key, String label) add,
  void Function(String from, String to) link,
  void Function(String id, String text) linkMentions,
) {
  if (money.loan.left > 0) add(LifeKind.money, loanNodeKey, 'Loan');
  if (money.rent > 0) add(LifeKind.money, rentNodeKey, 'Rent');

  final people = [
    for (final person in debtsOf(money))
      if (!person.isSettled) person,
  ];
  final owed = {
    for (final person in people)
      for (final (entry, share) in person.shares)
        if (!share.isSettled) entry.id,
  };
  // What somebody owes you for comes first, and then the latest.
  final entries = [...money.entries]
    ..sort(
      (a, b) => owed.contains(a.id) == owed.contains(b.id)
          ? b.date.compareTo(a.date)
          : owed.contains(a.id)
          ? -1
          : 1,
    );
  final nodeOfName = <String, String?>{};
  final nodeOfEntry = <int, String>{};
  for (final entry in entries) {
    if (entry.category == rentCategoryId && money.rent > 0) continue;
    final name = entry.place.isEmpty && entry.note.isNotEmpty
        ? entry.note
        : entryName(entry);
    final id = nodeOfName.putIfAbsent(
      name.toLowerCase(),
      () => add(LifeKind.money, entry.id, name),
    );
    if (id == null) continue;
    nodeOfEntry[entry.id] = id;
    linkMentions(id, '$name ${entry.note}');
  }
  for (final person in people) {
    final id = add(LifeKind.person, person.name.toLowerCase(), person.name);
    if (id == null) continue;
    for (final (entry, share) in person.shares) {
      final bill = nodeOfEntry[entry.id];
      if (bill != null && !share.isSettled) link(id, bill);
    }
  }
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
