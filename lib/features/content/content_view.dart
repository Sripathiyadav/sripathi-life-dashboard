import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/content_plan.dart';
import '../../domain/catalogue/notion_links.dart';
import '../../domain/models/content_item.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/info_widgets.dart';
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
      title: 'Content Pipeline',
      subtitle: 'IG + YT — tech, photography and life abroad',
      fillsWidth: true,
      firstColumn: [
        Wrap(
          spacing: 8,
          children: [
            for (final (tab, name) in const [
              (ContentTab.pipeline, 'Pipeline'),
              (ContentTab.ideas, 'Ideas'),
              (ContentTab.strategy, 'Strategy'),
            ])
              ChoicePill(
                text: name,
                selected: state.tab == tab,
                onTap: () => viewModel.showTab(tab),
              ),
          ],
        ),
        switch (state.tab) {
          ContentTab.pipeline => WidgetGrid(
            _pipeline(context, state, viewModel),
          ),
          ContentTab.ideas => WidgetGrid(_ideas(context, viewModel)),
          ContentTab.strategy => const ContentStrategy(),
        },
        const NotionLink(
          url: NotionLinks.content,
          label: 'Open Content Strategy in Notion',
        ),
      ],
    );
  }

  List<Spot> _pipeline(
    BuildContext context,
    ContentState state,
    ContentViewModel viewModel,
  ) => [
    Spot.medium(
      HomeWidget(
        title: '🎬 New piece',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Expanded(
              child: GlanceText(
                'Every week 2 IG posts and 1 YT Short. Batch film on free '
                'days.',
              ),
            ),
            FilledButton(
              onPressed: () => _openForm(context, viewModel),
              child: const Text('+ Add content piece'),
            ),
          ],
        ),
      ),
    ),
    Spot.small(
      NumberWidget(
        title: '✅ Posted',
        value: '${state.postedThisWeek}',
        caption: 'this week',
        color: AppColors.greenLight,
      ),
    ),
    Spot.small(
      NumberWidget(
        title: '💡 Ideas',
        value: '${state.ideas}',
        caption: '${state.inProgress} in progress',
        color: AppColors.accentLight,
      ),
    ),
    Spot.medium(
      HomeWidget(
        title: '⚖️ Balance',
        child: FitRows(
          rows: [
            GlanceRow('Tech / IT', end: '${state.techCount}'),
            GlanceRow('Photography', end: '${state.photoCount}'),
            GlanceRow(state.balanceText),
          ],
        ),
      ),
    ),
    for (final status in ContentStatus.values)
      for (final item in state.withStatus(status))
        Spot.medium(
          ItemWidget(
            key: ValueKey(item.id),
            onTap: () => _open(context, item),
            faded: item.status == ContentStatus.posted,
            leading: Text(
              item.status.label.split(' ').first,
              style: const TextStyle(fontSize: 24),
            ),
            title: item.title,
            lines: [
              (item.status.label.split(' ').last, _pillarColor(item.pillar)),
              ('${item.pillar} · ${item.format} · ${item.platform}', null),
            ],
          ),
        ),
  ];

  /// A carousel idea comes with finished slides.
  List<Spot> _ideas(BuildContext context, ContentViewModel viewModel) => [
    for (final idea in contentIdeas)
      Spot.medium(
        ItemWidget(
          leading: const Text('💡', style: TextStyle(fontSize: 24)),
          title: idea.title,
          lines: [
            (idea.pillar, _pillarColor(idea.pillar)),
            (
              idea.slides.isEmpty
                  ? idea.format
                  : '${idea.format} · ${idea.slides.length} slides ready',
              null,
            ),
          ],
          trailing: TextButton(
            onPressed: () => viewModel.addIdea(idea),
            child: const Text('+ Add'),
          ),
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

  void _open(BuildContext context, ContentItem opened) =>
      openSheet(context, (_, ref) {
        final item = ref
            .watch(contentViewModelProvider)
            .items
            .where((item) => item.id == opened.id)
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
}

Color? _pillarColor(String id) {
  final pillar = contentPillars.where((p) => p.id == id).firstOrNull;
  return pillar == null ? null : Color(pillar.color);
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
            style: TextButton.styleFrom(foregroundColor: AppColors.redLight),
            child: const Text('Delete'),
          ),
        ],
      ),
    ],
  );
}
