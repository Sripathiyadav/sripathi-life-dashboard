import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_controller.dart';
import '../../app/page_view_model.dart';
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
  });

  final AppData data;
  final ContentTab tab;
  final bool formOpen;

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

  @override
  ContentState stateFor(AppData data) =>
      ContentState(data: data, tab: _tab, formOpen: _formOpen);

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
        ),
        ...items,
      ],
    );
    _formOpen = false;
    refresh();
  }

  /// Adds a ready-made idea and shows it in the pipeline.
  void addIdea(ContentIdea idea) {
    addItem(
      title: idea.title,
      pillar: idea.pillar,
      format: idea.format,
      platform: idea.format.contains('YT') ? 'YT' : 'IG',
      status: ContentStatus.idea,
    );
    showTab(ContentTab.pipeline);
  }

  void setStatus(ContentItem item, ContentStatus status) => _update(
    (items) => [
      for (final i in items) i.id == item.id ? i.withStatus(status) : i,
    ],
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
