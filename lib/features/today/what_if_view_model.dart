import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/what_if.dart';
import '../../domain/rules/what_if_rules.dart';

/// One line of the What-if card.
class WhatIfRow {
  const WhatIfRow({
    required this.question,
    required this.depth,
    required this.childCount,
    required this.isClosed,
  });

  final WhatIf question;

  /// 0 for the top questions.
  final int depth;
  final int childCount;

  /// True while the questions below it are hidden.
  final bool isClosed;
}

/// Everything the What-if card shows.
class WhatIfState {
  const WhatIfState({
    required this.questions,
    required this.closed,
    this.addingBelow,
  });

  final List<WhatIf> questions;
  final Set<int> closed;

  /// The question that gets a new one below it, or null.
  final int? addingBelow;

  int get openCount => questions.where((q) => !q.settled).length;

  /// The tree as lines, every question right above the ones it led to.
  List<WhatIfRow> get rows => [..._rowsBelow(null, 0)];

  Iterable<WhatIfRow> _rowsBelow(int? parentId, int depth) sync* {
    for (final question in questionsBelow(questions, parentId)) {
      final isClosed = closed.contains(question.id);
      yield WhatIfRow(
        question: question,
        depth: depth,
        childCount: questionsBelow(questions, question.id).length,
        isClosed: isClosed,
      );
      if (!isClosed) yield* _rowsBelow(question.id, depth + 1);
    }
  }
}

final whatIfViewModelProvider =
    NotifierProvider.autoDispose<WhatIfViewModel, WhatIfState>(
      WhatIfViewModel.new,
    );

class WhatIfViewModel extends PageViewModel<WhatIfState> {
  final _closed = <int>{};
  int? _addingBelow;

  @override
  WhatIfState stateFor(AppData data) => WhatIfState(
    questions: data.whatIfs,
    closed: {..._closed},
    addingBelow: _addingBelow,
  );

  /// Parks a question at the top, or below [parentId].
  void add(String text, {int? parentId}) {
    _addingBelow = null;
    if (text.trim().isEmpty) return refresh();
    // Two questions added within one millisecond still need their own ids.
    var id = newId(ref);
    while (data.whatIfs.any((q) => q.id == id)) {
      id++;
    }
    _update(
      (all) => [...all, WhatIf(id: id, parentId: parentId, text: text.trim())],
    );
  }

  /// Opens the field below [question], or closes it again.
  void toggleAdding(WhatIf question) {
    _addingBelow = _addingBelow == question.id ? null : question.id;
    _closed.remove(question.id);
    refresh();
  }

  /// Hides or shows the questions below [question].
  void toggleBranch(WhatIf question) {
    if (!_closed.remove(question.id)) _closed.add(question.id);
    refresh();
  }

  void toggleSettled(WhatIf question) => _update(
    (all) => [
      for (final q in all)
        q.id == question.id ? q.copyWith(settled: !q.settled) : q,
    ],
  );

  /// Also deletes the questions below it.
  void delete(WhatIf question) =>
      _update((all) => withoutBranch(all, question));

  void _update(List<WhatIf> Function(List<WhatIf> all) change) =>
      update((data) => data.copyWith(whatIfs: change(data.whatIfs)));
}
