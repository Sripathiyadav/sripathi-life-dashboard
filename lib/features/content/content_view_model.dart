import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
import '../../domain/catalogue/content_plan.dart';
import '../../domain/models/app_data.dart';
import '../../domain/models/content_item.dart';
import '../../domain/rules/dates.dart';

enum ContentTab { pipeline, ideas, strategy }

/// Everything the Content page shows.
class ContentState {
  const ContentState({
    required this.data,
    this.tab = ContentTab.pipeline,
    this.formOpen = false,
    this.openId,
  });

  final AppData data;
  final ContentTab tab;
  final bool formOpen;

  /// The piece whose text is open, or null.
  final int? openId;

  bool isOpen(ContentItem item) => item.id == openId;

  int get techCount => _countIn(techSide);
  int get photoCount => _countIn(photoSide);
  int _countIn(Set<String> pillars) =>
      items.where((item) => pillars.contains(item.pillar)).length;

  /// Which side needs the next piece.
  String get balanceText => switch (techCount - photoCount) {
    0 => 'In balance. Pick what you like.',
    > 0 => 'Next up: 📸 photography',
    _ => 'Next up: 💻 tech / IT',
  };

  List<ContentItem> get items => data.contentItems;
  List<ContentItem> withStatus(ContentStatus status) => [
    for (final item in items)
      if (item.status == status) item,
  ];

  /// Posted pieces that were added in the last 7 days.
  int get postedThisWeek {
    final weekAgo = addDays(data.today, -7);
    return withStatus(ContentStatus.posted)
        .where((item) => item.createdAt.compareTo(weekAgo) >= 0)
        .length;
  }

  int get inProgress => items.length - ideas - posted;
  int get ideas => withStatus(ContentStatus.idea).length;
  int get posted => withStatus(ContentStatus.posted).length;
}

final contentViewModelProvider =
    NotifierProvider.autoDispose<ContentViewModel, ContentState>(
      ContentViewModel.new,
    );

class ContentViewModel extends PageViewModel<ContentState> {
  var _tab = ContentTab.pipeline;
  var _formOpen = false;
  int? _openId;

  @override
  ContentState stateFor(AppData data) =>
      ContentState(data: data, tab: _tab, formOpen: _formOpen, openId: _openId);

  /// Opens the text of a piece, or closes it again.
  void toggleOpen(ContentItem item) {
    _openId = _openId == item.id ? null : item.id;
    refresh();
  }

  void showTab(ContentTab tab) {
    _tab = tab;
    refresh();
  }

  void toggleForm() {
    _formOpen = !_formOpen;
    refresh();
  }

  /// Adds the piece from the form.
  void addItem({
    required String title,
    required String pillar,
    required String format,
    required String platform,
    required ContentStatus status,
    String script = '',
  }) {
    if (title.trim().isEmpty) return;
    _update(
      (items) => [
        ContentItem(
          id: newId(ref),
          title: title.trim(),
          pillar: pillar,
          format: format,
          platform: platform,
          status: status,
          createdAt: data.today,
          script: script,
        ),
        ...items,
      ],
    );
    _formOpen = false;
    refresh();
  }

  /// Adds a ready-made idea and shows it in the pipeline. A carousel with
  /// finished slides counts as scripted.
  void addIdea(ContentIdea idea) {
    addItem(
      title: idea.title,
      pillar: idea.pillar,
      format: idea.format,
      platform: idea.format.contains('YT') ? 'YT' : 'IG',
      status: idea.slides.isEmpty ? ContentStatus.idea : ContentStatus.scripted,
      script: idea.script,
    );
    showTab(ContentTab.pipeline);
  }

  void setStatus(ContentItem item, ContentStatus status) =>
      _edit(item, (item) => item.copyWith(status: status));

  void setScript(ContentItem item, String script) =>
      _edit(item, (item) => item.copyWith(script: script));

  void _edit(ContentItem item, ContentItem Function(ContentItem item) change) =>
      _update(
        (items) => [for (final i in items) i.id == item.id ? change(i) : i],
      );

  void delete(ContentItem item) => _update(
    (items) => [
      for (final i in items)
        if (i.id != item.id) i,
    ],
  );

  void _update(List<ContentItem> Function(List<ContentItem> items) change) =>
      update((data) => data.copyWith(contentItems: change(data.contentItems)));
}
