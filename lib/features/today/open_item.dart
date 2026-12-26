import 'package:flutter/widgets.dart';

import '../../domain/models/app_data.dart';
import '../../domain/models/connection.dart';
import '../../domain/rules/calendar_rules.dart';
import '../../domain/rules/connection_rules.dart';
import '../calendar/calendar_view.dart';
import '../content/content_view.dart';
import '../exams/exams_view.dart';
import '../goals/goals_view.dart';
import '../habits/habits_view.dart';
import '../jobs/jobs_view.dart';
import '../money/money_view.dart';
import '../projects/projects_view.dart';
import '../uni/uni_view.dart';
import 'what_if_widget.dart';

/// Opens the item behind a point of the graph, on top of Today.
void openItem(BuildContext context, AppData data, LifeNode node) {
  final key = node.key;
  switch (node.kind) {
    case LifeKind.center:
      break; // only shows its links
    case LifeKind.habit:
      openHabit(context, key);
    case LifeKind.goal:
      openGoal(context, int.parse(key));
    case LifeKind.project:
      openProject(context, key);
    case LifeKind.exam:
      openExam(context, key);
    case LifeKind.plan:
      final plan = data.events.where((e) => '${e.id}' == key).firstOrNull;
      if (plan == null) return;
      openPlan(context, plan, nextDateOf(plan, data.today) ?? plan.date);
    case LifeKind.job:
      openJob(context, int.parse(key));
    case LifeKind.uni:
      openUni(context, int.parse(key));
    case LifeKind.money when key == loanNodeKey:
      openLoan(context);
    case LifeKind.money when key == rentNodeKey:
      openRent(context);
    case LifeKind.money:
      openEntry(context, int.parse(key));
    case LifeKind.person:
      openPerson(context, key);
    case LifeKind.content:
      openContent(context, int.parse(key));
    case LifeKind.whatIf:
      openWhatIfs(context);
  }
}
