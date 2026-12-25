import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/uni_application.dart';
import '../../domain/rules/dates.dart';

/// Everything the Uni page shows.
class UniState {
  const UniState({required this.data, this.openId});

  final AppData data;

  /// The application whose details are open, or null.
  final int? openId;

  String get today => data.today;
  List<UniApplication> get unis => data.unis;
  bool isOpen(UniApplication uni) => uni.id == openId;

  /// Null without a deadline, and once the uni has decided.
  int? daysLeft(UniApplication uni) =>
      uni.deadline.isEmpty || uni.status.isDecided
      ? null
      : daysBetween(today, uni.deadline);
}

final uniViewModelProvider =
    NotifierProvider.autoDispose<UniViewModel, UniState>(UniViewModel.new);

class UniViewModel extends PageViewModel<UniState> {
  int? _openId;

  @override
  UniState stateFor(AppData data) => UniState(data: data, openId: _openId);

  /// Opens the details of an application, or closes them again.
  void toggleOpen(UniApplication uni) {
    _openId = _openId == uni.id ? null : uni.id;
    refresh();
  }

  /// Adds a university and opens its details.
  void add(String university) {
    if (university.trim().isEmpty) return;
    final uni = UniApplication(id: newId(ref), university: university.trim());
    _openId = uni.id;
    _update((unis) => [...unis, uni]);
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
