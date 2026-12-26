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

  /// What still needs you first, then what is sent, then what is decided. The
  /// nearest deadline comes first in each group.
  List<UniApplication> get unis {
    int group(UniApplication uni) => uni.status.isOpen
        ? 0
        : uni.status.isDecided
        ? 2
        : 1;
    String order(UniApplication uni) =>
        '${group(uni)} ${uni.deadline.isEmpty ? '9' : uni.deadline} '
        '${uni.university} ${uni.id}';
    return [...data.unis]..sort((a, b) => order(a).compareTo(order(b)));
  }

  /// Null without a deadline, and once you have applied.
  int? daysLeft(UniApplication uni) =>
      uni.deadline.isEmpty || !uni.status.isOpen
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
