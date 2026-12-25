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
      firstColumn: [
        const NotionLink(
          url: NotionLinks.content,
          label: 'Open Content Strategy in Notion',
        ),
        EqualRow(
          children: [
            NumberCard(
              value: '${state.postedThisWeek}',
              caption: 'Posted this week',
              color: AppColors.greenLight,
            ),
            NumberCard(
              value: '${state.inProgress}',
              caption: 'In progress',
              color: AppColors.amberLight,
            ),
            NumberCard(
              value: '${state.ideas}',
              caption: 'Ideas banked',
              color: AppColors.accentLight,
            ),
          ],
        ),
        AppCard(
          lineColor: const Color(0x557FD6D9),
          child: Text(
            '🎯 Weekly target: 2× IG posts + 1× YT Short · Batch film on free '
            'days\n⚖️ Tech / IT ${state.techCount} · Photography '
            '${state.photoCount} · ${state.balanceText}',
            style: AppText.small.copyWith(
              color: AppColors.textMuted,
              height: 1.6,
            ),
          ),
        ),
      ],
      secondColumn: [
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
        ...switch (state.tab) {
          ContentTab.pipeline => _pipeline(state, viewModel),
          ContentTab.ideas => _ideas(viewModel),
          ContentTab.strategy => const [ContentStrategy()],
        },
      ],
    );
  }

  List<Widget> _pipeline(ContentState state, ContentViewModel viewModel) => [
    FilledButton(
      onPressed: viewModel.toggleForm,
      child: const Text('+ Add content piece'),
    ),
    if (state.formOpen)
      ContentForm(onAdd: viewModel.addItem, onCancel: viewModel.toggleForm),
    if (state.items.isEmpty)
      const EmptyState(
        emoji: '🎬',
        title: 'No content yet',
        subtitle: 'Add your first piece above',
      ),
    for (final status in ContentStatus.values)
      if (state.withStatus(status) case final items when items.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text('${status.label} (${items.length})', style: AppText.small),
            for (final item in items)
              _ItemCard(
                key: ValueKey(item.id),
                item: item,
                isOpen: state.isOpen(item),
                onOpen: () => viewModel.toggleOpen(item),
                onScript: (text) => viewModel.setScript(item, text),
                onStatus: (status) => viewModel.setStatus(item, status),
                onDelete: () => viewModel.delete(item),
              ),
          ],
        ),
  ];

  List<Widget> _ideas(ContentViewModel viewModel) => [
    const Text(
      'Tap an idea to add it to the pipeline. The carousels come with '
      'finished slides.',
      style: AppText.small,
    ),
    for (final idea in contentIdeas)
      _IdeaCard(idea: idea, onAdd: () => viewModel.addIdea(idea)),
  ];
}

/// The name of a pillar in its colour.
class PillarPill extends StatelessWidget {
  const PillarPill(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final pillar = contentPillars.where((p) => p.id == id).firstOrNull;
    return Pill(
      id,
      color: pillar == null ? AppColors.textMuted : Color(pillar.color),
    );
  }
}

class _IdeaCard extends StatelessWidget {
  const _IdeaCard({required this.idea, required this.onAdd});

  final ContentIdea idea;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(idea.title, style: AppText.body),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  PillarPill(idea.pillar),
                  Text(
                    idea.slides.isEmpty
                        ? idea.format
                        : '${idea.format} · ${idea.slides.length} slides ready',
                    style: AppText.small,
                  ),
                ],
              ),
            ],
          ),
        ),
        TextButton(onPressed: onAdd, child: const Text('+ Add')),
      ],
    ),
  );
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    super.key,
    required this.item,
    required this.isOpen,
    required this.onOpen,
    required this.onScript,
    required this.onStatus,
    required this.onDelete,
  });

  final ContentItem item;

  /// True while the text is shown.
  final bool isOpen;
  final VoidCallback onOpen;
  final ValueChanged<String> onScript;
  final ValueChanged<ContentStatus> onStatus;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [_top(), if (isOpen) ..._script()],
    ),
  );

  List<Widget> _script() => [
    AppTextField(
      name: 'Text of ${item.title}',
      initialValue: item.script,
      hint: 'Slides, script or caption...',
      maxLines: 12,
      onChanged: onScript,
    ),
    Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: () => Clipboard.setData(ClipboardData(text: item.script)),
        child: const Text('Copy text'),
      ),
    ),
  ];

  Widget _top() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(item.title, style: AppText.strong),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PillarPill(item.pillar),
                Text(item.format, style: AppText.small),
                Text(item.platform, style: AppText.small),
              ],
            ),
            TextButton(
              onPressed: onOpen,
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: Text(
                isOpen
                    ? 'Close text'
                    : item.script.isEmpty
                    ? 'Write text'
                    : 'Open text',
              ),
            ),
          ],
        ),
      ),
      SizedBox(
        width: 132,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AppDropdown(
              name: 'Status of ${item.title}',
              value: item.status,
              options: {
                for (final status in ContentStatus.values) status: status.label,
              },
              onChanged: onStatus,
            ),
            TextButton(
              onPressed: onDelete,
              style: TextButton.styleFrom(foregroundColor: AppColors.textFaint),
              child: const Text('delete'),
            ),
          ],
        ),
      ),
    ],
  );
}
