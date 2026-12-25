import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/uni_application.dart';
import '../../domain/rules/dates.dart';

/// Everything the Uni page shows.
class UniState {
  const UniState(this.data);

  final AppData data;

  String get today => data.today;
  List<UniApplication> get unis => data.unis;

  /// Null without a deadline, and once the uni has decided.
  int? daysLeft(UniApplication uni) =>
      uni.deadline.isEmpty || uni.status.isDecided
      ? null
      : daysBetween(today, uni.deadline);
}

final uniViewModelProvider =
    NotifierProvider.autoDispose<UniViewModel, UniState>(UniViewModel.new);

class UniViewModel extends PageViewModel<UniState> {
  @override
  UniState stateFor(AppData data) => UniState(data);

  /// Adds a university and returns its id, or null without a name.
  int? add(String university) {
    if (university.trim().isEmpty) return null;
    final uni = UniApplication(id: newId(ref), university: university.trim());
    _update((unis) => [...unis, uni]);
    return uni.id;
  }

  void edit(
    UniApplication uni,
    UniApplication Function(UniApplication uni) change,
  ) =>
      _update((unis) => [for (final u in unis) u.id == uni.id ? change(u) : u]);

  void delete(UniApplication uni) => _update(
    (unis) => [
      for (final u in unis)
        if (u.id != uni.id) u,
    ],
  );

  void _update(
    List<UniApplication> Function(List<UniApplication> unis) change,
  ) => update((data) => data.copyWith(unis: change(data.unis)));
}
