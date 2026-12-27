import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/extra_todo.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/sheet.dart';
import 'tick_row.dart';
import 'today_view_model.dart';

/// To-dos that come up once, and a field for a new one. An open one comes back
/// every day. A tap on a line ticks it off; a tap on the rest opens them all,
/// to delete one.
class ExtrasWidget extends StatelessWidget {
  const ExtrasWidget({super.key, required this.state, required this.viewModel});

  final TodayState state;
  final TodayViewModel viewModel;

  /// This many lines fit below the field of a medium widget.
  static const fitsMedium = 2;

  @override
  Widget build(BuildContext context) {
    final extras = state.extras;
    return HomeWidget(
      title: extras.isEmpty
          ? 'Extra to-dos'
          : 'Extra to-dos · ${state.extrasDone}/${extras.length} done',
      onTap: () => openSheet(
        context,
        (_, _) =>
            const SheetContent(title: 'Extra to-dos', child: _AllExtras()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          // On top, so that it stays in place when the widget grows.
          QuickAddField(hint: 'Add an extra to-do', onAdd: viewModel.addExtra),
          Expanded(
            child: extras.isEmpty
                ? const GlanceText(
                    'Extra work, going out, the salon... Each one stays until you '
                    'tick it off or delete it.',
                  )
                : FitRows(
                    minHeight: 22,
                    maxHeight: 42,
                    rows: [
                      for (final extra in extras)
                        TickRow(
                          text: extra.text,
                          done: extra.isDone,
                          onTap: () => viewModel.toggleExtra(extra),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _AllExtras extends ConsumerWidget {
  const _AllExtras();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final extras = ref.watch(todayViewModelProvider).extras;
    final viewModel = ref.read(todayViewModelProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        QuickAddField(hint: 'Add an extra to-do', onAdd: viewModel.addExtra),
        for (final extra in extras) _ExtraTile(extra, viewModel),
      ],
    );
  }
}

class _ExtraTile extends StatelessWidget {
  const _ExtraTile(this.extra, this.viewModel);

  final ExtraTodo extra;
  final TodayViewModel viewModel;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.raised,
    borderRadius: BorderRadius.circular(AppRadius.box),
    clipBehavior: Clip.antiAlias,
    child: Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: TickRow(
                text: extra.text,
                done: extra.isDone,
                maxLines: null,
                onTap: () => viewModel.toggleExtra(extra),
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: () => viewModel.deleteExtra(extra),
          tooltip: 'Delete ${extra.text}',
          iconSize: 18,
          color: AppColors.textMuted,
          icon: const Icon(Icons.close),
        ),
      ],
    ),
  );
}
