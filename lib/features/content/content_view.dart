import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/content_plan.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/models/content_item.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/progress_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'content_form.dart';
import 'content_strategy.dart';
import 'content_view_model.dart';

/// Content from idea to posted, with ready-made ideas and the strategy.
class ContentView extends ConsumerWidget {
  const ContentView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(contentViewModelProvider);
    final viewModel = ref.read(contentViewModelProvider.notifier);

    return AppPage(
      title: 'Content',
      subtitle: 'From idea to posted',
      action: const NotionButton(NotionLinks.content),
      children: [
        PillGroup(
          options: const {
            ContentTab.pipeline: 'Pipeline',
            ContentTab.ideas: 'Ideas',
            ContentTab.strategy: 'Strategy',
          },
          selected: state.tab,
          onSelect: viewModel.showTab,
        ),
        ...switch (state.tab) {
          ContentTab.pipeline => _pipeline(context, state, viewModel),
          ContentTab.ideas => [_Ideas(onAdd: viewModel.addIdea)],
          ContentTab.strategy => const [ContentStrategy()],
        },
      ],
    );
  }

  List<Widget> _pipeline(
    BuildContext context,
    ContentState state,
    ContentViewModel viewModel,
  ) => [
    PageColumns([
      PageColumn([
        StatsCard([
          Stat('Posted', '${state.postedThisWeek}', 'this week'),
          Stat('Ideas', '${state.ideas}', 'waiting'),
          Stat('Started', '${state.inProgress}', 'in progress'),
        ]),
      ], width: 1.618),
      PageColumn([
        AppCard(
          title: 'Balance',
          end: state.balanceText,
          child: RowList([
            ListRow('Tech and IT', end: '${state.techCount}'),
            ListRow('Photography', end: '${state.photoCount}'),
          ]),
        ),
      ]),
    ]),
    _Pipeline(state: state, onAdd: () => _openForm(context, viewModel)),
    AppCard(
      title: 'Every week',
      child: Text(
        'Two Instagram posts and one YouTube Short. Film several on a free '
        'day.',
        style: AppText.body.copyWith(color: AppColors.textMuted),
      ),
    ),
  ];

  void _openForm(BuildContext context, ContentViewModel viewModel) => openSheet(
    context,
    (context, _) => SheetContent(
      title: 'New piece',
      child: ContentForm(
        onAdd: viewModel.addItem,
        onClose: () => Navigator.pop(context),
      ),
    ),
  );
}

/// Every piece under how far it is: side by side on a wide screen, below each
/// other on a phone.
class _Pipeline extends StatelessWidget {
  const _Pipeline({required this.state, required this.onAdd});

  final ContentState state;
  final VoidCallback onAdd;

  static const _addLabel = 'Add a piece';

  Widget _items(BuildContext context, ContentStatus status) => RowList([
    for (final item in state.withStatus(status))
      ListRow(
        item.title,
        sub: '${pillarName(item.pillar)}, ${item.format}',
        onTap: () => openContent(context, item.id),
      ),
  ]);

  @override
  Widget build(BuildContext context) {
    String count(ContentStatus status) => '${state.withStatus(status).length}';
    if (!AppPage.isWide(context)) {
      return AppCard(
        title: 'Pipeline',
        onAdd: onAdd,
        addLabel: _addLabel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpace.m,
          children: [
            for (final status in ContentStatus.values)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SpacedText(status.label, count(status)),
                  _items(context, status),
                ],
              ),
          ],
        ),
      );
    }
    return AppSurface(
      child: Stack(
        children: [
          Segments([
            for (final status in ContentStatus.values)
              Segment(
                child: Padding(
                  // Keeps the last one clear of the plus.
                  padding: EdgeInsets.only(
                    bottom: status == ContentStatus.values.last
                        ? PlusButton.size + AppSpace.m
                        : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpace.m,
                    children: [
                      CardHeading(status.label, end: count(status)),
                      _items(context, status),
                    ],
                  ),
                ),
              ),
          ]),
          Positioned(
            right: AppSpace.l,
            bottom: AppSpace.l,
            child: PlusButton(label: _addLabel, onTap: onAdd),
          ),
        ],
      ),
    );
  }
}

/// Ready-made ideas. A carousel comes with finished slides.
class _Ideas extends StatelessWidget {
  const _Ideas({required this.onAdd});

  final ValueChanged<ContentIdea> onAdd;

  @override
  Widget build(BuildContext context) => AppCard(
    title: 'Ready-made ideas',
    end: '${contentIdeas.length} ideas',
    child: RowList([
      for (final idea in contentIdeas)
        ListRow(
          idea.title,
          sub: [
            pillarName(idea.pillar),
            idea.format,
            if (idea.slides.isNotEmpty) '${idea.slides.length} slides ready',
          ].join(', '),
          trailing: OutlinedButton(
            onPressed: () => onAdd(idea),
            child: const Text('Add'),
          ),
        ),
    ]),
  );
}

/// The text of a piece, and how far it is.
class _ItemDetails extends StatelessWidget {
  const _ItemDetails({required this.item, required this.viewModel});

  final ContentItem item;
  final ContentViewModel viewModel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Labelled(
        label: 'Status',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final status in ContentStatus.values)
              ChoicePill(
                text: status.label,
                selected: status == item.status,
                onTap: () => viewModel.setStatus(item, status),
              ),
          ],
        ),
      ),
      Labelled(
        label: 'Text',
        child: AppTextField(
          name: 'Text of ${item.title}',
          initialValue: item.script,
          hint: 'Slides, script or caption...',
          maxLines: 12,
          onChanged: (text) => viewModel.setScript(item, text),
        ),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () =>
                Clipboard.setData(ClipboardData(text: item.script)),
            child: const Text('Copy text'),
          ),
          TextButton(
            onPressed: () async {
              if (await confirmDelete(context, 'Delete "${item.title}"?')) {
                viewModel.delete(item);
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    ],
  );
}

/// Shows one piece of content.
void openContent(BuildContext context, int id) => openSheet(context, (_, ref) {
  final item = ref
      .watch(contentViewModelProvider)
      .items
      .where((item) => item.id == id)
      .firstOrNull;
  return item == null
      ? null
      : SheetContent(
          title: item.title,
          child: _ItemDetails(
            item: item,
            viewModel: ref.read(contentViewModelProvider.notifier),
          ),
        );
});
