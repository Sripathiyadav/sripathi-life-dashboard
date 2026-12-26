import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/catalogue/weekly_review_options.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/day_log.dart';
import '../../domain/models/weekly_review.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/numbers.dart';
import '../../domain/rules/review_rules.dart';
import '../../domain/rules/xp_rules.dart' as rules;

/// How many reviews are kept, and how many of them the page lists.
const _keptReviews = 12;
const _listedReviews = 6;

/// The questions of the review, in the order they are asked.
enum ReviewQuestion {
  numbers('Do these numbers look right?'),
  whatWorked('What actually worked this week?'),
  whatBroke('What broke down and why?'),
  priority('Next week: what is your ONE non-negotiable priority?'),
  theme("What is next week's theme?"),
  badge('Which badge did you earn?');

  const ReviewQuestion(this.text);

  final String text;

  /// True once [review] has an answer to this question.
  bool isAnswered(WeeklyReview review) => switch (this) {
    numbers => review.actuals.isNotEmpty,
    whatWorked => review.whatWorked.isNotEmpty,
    whatBroke => review.whatBroke.isNotEmpty,
    priority => review.nextWeekPriority.isNotEmpty,
    theme => review.theme.isNotEmpty,
    badge => review.badge.isNotEmpty,
  };
}

/// Everything the Weekly review page shows.
class WeeklyState {
  const WeeklyState({
    required this.data,
    required this.review,
    required this.question,
    required this.weekLogs,
  });

  final AppData data;

  /// This week's review.
  final WeeklyReview review;

  /// The question on screen, or null when the review is finished.
  final ReviewQuestion? question;

  /// The ticked habits of the week, or null while they are loading.
  final List<DayLog>? weekLogs;

  bool get isLoading => weekLogs == null;

  /// XP earned from habits in the week of the review.
  int get xp => data.weekXp[review.weekKey] ?? 0;
  String get grade => rules.weekGrade(xp);

  /// What your ticked habits add up to.
  String countedText(WeeklyTarget target) =>
      numberText(countedFor(target, weekLogs ?? const [], data.jobs));

  /// Your own number, or the counted one until you change it.
  String actualText(WeeklyTarget target) =>
      review.actuals[target.id] ?? countedText(target);

  int percentFor(WeeklyTarget target) =>
      rules.percentOf(parseNumber(actualText(target)) ?? 0, target.target);

  /// The reviews of earlier weeks.
  List<WeeklyReview> get pastReviews => [
    for (final past in data.weeklyReviews)
      if (past.weekKey != review.weekKey) past,
  ].take(_listedReviews).toList();
}

final weeklyViewModelProvider =
    NotifierProvider.autoDispose<WeeklyViewModel, WeeklyState>(
      WeeklyViewModel.new,
    );

class WeeklyViewModel extends PageViewModel<WeeklyState> {
  late var _review = _savedReview();

  /// Goes on with the first open question, so a break loses nothing.
  late var _question = ReviewQuestion.values
      .where((question) => !question.isAnswered(_review))
      .firstOrNull;
  List<DayLog>? _weekLogs;
  var _isClosed = false;

  @override
  WeeklyState build() {
    ref.onDispose(() => _isClosed = true);
    _loadWeek();
    return super.build();
  }

  @override
  WeeklyState stateFor(AppData data) => WeeklyState(
    data: data,
    review: _review,
    question: _question,
    weekLogs: _weekLogs,
  );

  /// This week's review: the saved one, or an empty one.
  WeeklyReview _savedReview() {
    final week = weekKeyOf(data.today);
    return data.weeklyReviews.firstWhere(
      (review) => review.weekKey == week,
      orElse: () => WeeklyReview(weekKey: week),
    );
  }

  Future<void> _loadWeek() async {
    final logs = await ref
        .read(appDataRepositoryProvider)
        .loadDays(weekDays(_review.weekKey));
    if (_isClosed) return;
    _weekLogs = logs;
    refresh();
  }

  void setActual(WeeklyTarget target, String text) =>
      _edit((r) => r.copyWith(actuals: {...r.actuals, target.id: text}));
  void setWhatWorked(String text) => _edit((r) => r.copyWith(whatWorked: text));
  void setWhatBroke(String text) => _edit((r) => r.copyWith(whatBroke: text));
  void setPriority(String text) =>
      _edit((r) => r.copyWith(nextWeekPriority: text));
  void setTheme(String theme) => _edit((r) => r.copyWith(theme: theme));
  void setBadge(String badge) => _edit((r) => r.copyWith(badge: badge));

  void _edit(WeeklyReview Function(WeeklyReview review) change) {
    _review = change(_review);
    refresh();
  }

  /// Saves the answer and asks the next question. After the last one the
  /// review is finished.
  void next() {
    final question = _question;
    if (question == null) return;
    if (question == ReviewQuestion.numbers) _keepNumbers();
    _question = ReviewQuestion.values.elementAtOrNull(question.index + 1);
    _save();
  }

  void back() {
    final question = _question;
    if (question == null || question.index == 0) return;
    _question = ReviewQuestion.values[question.index - 1];
    refresh();
  }

  /// Goes through a finished review again.
  void startAgain() {
    _question = ReviewQuestion.values.first;
    refresh();
  }

  /// The numbers on screen become part of the review.
  void _keepNumbers() => _review = _review.copyWith(
    actuals: {
      for (final target in weeklyTargets) target.id: state.actualText(target),
    },
  );

  /// Saves the review in place of an earlier one for the same week.
  void _save() {
    _review = _review.copyWith(xpEarned: state.xp);
    update(
      (data) => data.copyWith(
        weeklyReviews: [
          _review,
          for (final r in data.weeklyReviews)
            if (r.weekKey != _review.weekKey) r,
        ].take(_keptReviews).toList(),
      ),
    );
  }
}
