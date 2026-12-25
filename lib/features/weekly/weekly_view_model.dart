import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/weekly_review.dart';
import '../../domain/rules/dates.dart';
import '../../domain/rules/numbers.dart';
import '../../domain/rules/xp_rules.dart' as rules;

/// How many reviews are kept, and how many of them the page lists.
const _keptReviews = 12;
const _listedReviews = 6;

/// Everything the Weekly review page shows.
class WeeklyState {
  const WeeklyState({
    required this.data,
    required this.review,
    this.justSaved = false,
  });

  final AppData data;

  /// The review being written. It is only kept once it is saved.
  final WeeklyReview review;

  /// True for a moment after saving.
  final bool justSaved;

  /// XP earned from habits in the week of the review.
  int get xp => data.weekXp[review.weekKey] ?? 0;
  String get grade => rules.weekGrade(xp);

  int percentFor(WeeklyTarget target) => rules.percentOf(
    parseNumber(review.actuals[target.id] ?? '') ?? 0,
    target.target,
  );

  List<WeeklyReview> get pastReviews =>
      data.weeklyReviews.take(_listedReviews).toList();
}

final weeklyViewModelProvider =
    NotifierProvider.autoDispose<WeeklyViewModel, WeeklyState>(
      WeeklyViewModel.new,
    );

class WeeklyViewModel extends PageViewModel<WeeklyState> {
  late var _review = _savedReview(data);
  var _justSaved = false;
  Timer? _hideSaved;

  /// This week's review: the saved one, or an empty one.
  WeeklyReview _savedReview(AppData data) {
    final week = weekKeyOf(data.today);
    return data.weeklyReviews.firstWhere(
      (review) => review.weekKey == week,
      orElse: () => WeeklyReview(weekKey: week),
    );
  }

  @override
  WeeklyState build() {
    ref.onDispose(() => _hideSaved?.cancel());
    return super.build();
  }

  @override
  WeeklyState stateFor(AppData data) =>
      WeeklyState(data: data, review: _review, justSaved: _justSaved);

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

  /// Saves the review in place of an earlier one for the same week.
  void save() {
    final review = _review.copyWith(xpEarned: state.xp);
    update(
      (data) => data.copyWith(
        weeklyReviews: [
          review,
          for (final r in data.weeklyReviews)
            if (r.weekKey != review.weekKey) r,
        ].take(_keptReviews).toList(),
      ),
    );
    _showSaved(true);
    _hideSaved?.cancel();
    _hideSaved = Timer(const Duration(seconds: 2), () => _showSaved(false));
  }

  void _showSaved(bool value) {
    _justSaved = value;
    refresh();
  }
}
