import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/daily_todo.dart';
import '../../domain/models/extra_todo.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/item_icons.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'tick_row.dart';
import 'today_view_model.dart';

/// Today's to-dos: the main task, the habits of this kind of day, and your own
/// ones, which come back every day.
class TodoCard extends StatelessWidget {
  const TodoCard({super.key, required this.state, required this.viewModel});

  final TodayState state;
  final TodayViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final newLevel = state.newLevel;
    return Semantics(
      explicitChildNodes: true,
      liveRegion: newLevel != null,
      child: AppCard(
        title: newLevel == null
            ? 'To-do'
            : 'Level ${newLevel.number}: ${newLevel.badge}',
        titleColor: newLevel == null ? null : AppColors.accent,
        trailing: HeadingLink(
          '${state.todosDone} of ${state.todoCount} done',
          onTap: () => openSheet(
            context,
            (_, _) => const SheetContent(title: 'To-do', child: _AllTodos()),
          ),
        ),
        onAdd: () => openAddSheet(
          context,
          title: 'Add a to-do',
          hint: 'What do you want to do every day?',
          note:
              'It comes back every day, until you delete it. Something that '
              'comes up once belongs in Extra to-do.',
          onAdd: viewModel.addDaily,
        ),
        addLabel: 'Add a to-do',
        hasRoomForAdd: true,
        child: RowsBesidePlus([
          _MainTaskRow(state: state, viewModel: viewModel),
          for (final habit in state.habits)
            TickRow(
              text: habitName(habit.label),
              done: state.isDone(habit),
              onTap: () => viewModel.toggleHabit(habit),
            ),
          if (state.mode == null)
            ListRow('Pick Work, Free or Exam to see your to-dos.'),
          for (final daily in state.dailies)
            TickRow(
              key: ValueKey(daily.id),
              text: daily.text,
              done: state.isDailyDone(daily),
              onTap: () => viewModel.toggleDaily(daily),
            ),
        ]),
      ),
    );
  }
}

class _MainTaskRow extends StatelessWidget {
  const _MainTaskRow({required this.state, required this.viewModel});

  final TodayState state;
  final TodayViewModel viewModel;

  void _edit(BuildContext context) => openSheet(
    context,
    (sheet, _) => SheetContent(
      title: 'Main task',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpace.m,
        children: [
          AppTextField(
            name: 'Main task',
            initialValue: state.mainTask,
            hint: 'The one thing to get done today',
            autofocus: true,
            onChanged: viewModel.setMainTask,
            onSubmitted: () => Navigator.pop(sheet),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () => Navigator.pop(sheet),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (state.mainTask.isEmpty) {
      return Tappable(
        onTap: () => _edit(context),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: rowHeight(context)),
          child: Row(
            spacing: AppSpace.m,
            children: [
              SizedBox.square(
                dimension: 18,
                child: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppColors.accent,
                ),
              ),
              Expanded(
                child: Text(
                  'Choose your main task',
                  style: AppText.body.copyWith(color: AppColors.accent),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return TickRow(
      text: state.mainTask,
      done: state.mainTaskDone,
      isMain: true,
      onTap: viewModel.toggleMainTask,
      trailing: Tooltip(
        message: 'Change the main task',
        child: InkWell(
          onTap: () => _edit(context),
          borderRadius: BorderRadius.circular(AppSpace.s),
          child: Padding(
            padding: const EdgeInsets.only(left: 8, top: 8, bottom: 8),
            child: Text(
              'Main task',
              style: AppText.small.copyWith(color: AppColors.accent),
            ),
          ),
        ),
      ),
    );
  }
}

/// The same list with the note of every habit. Your own ones can be deleted.
class _AllTodos extends ConsumerWidget {
  const _AllTodos();

  Future<void> _delete(
    BuildContext context,
    TodayViewModel viewModel,
    DailyTodo daily,
  ) async {
    if (await confirmDelete(
      context,
      'Delete "${daily.text}"? It will not come back tomorrow.',
    )) {
      viewModel.deleteDaily(daily);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(todayViewModelProvider);
    final viewModel = ref.read(todayViewModelProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.m,
      children: [
        Text(
          state.mode == null
              ? 'Pick Work, Free or Exam to see the habits of the day.'
              : '${state.xpToday} of ${state.maxXp} XP today',
          style: AppText.small,
        ),
        RowList([
          for (final habit in state.habits)
            TickRow(
              text: habitName(habit.label),
              note: habit.note,
              done: state.isDone(habit),
              onTap: () => viewModel.toggleHabit(habit),
              trailing: Padding(
                padding: const EdgeInsets.only(left: AppSpace.m),
                child: Text('+${habit.xp}', style: AppText.small),
              ),
            ),
          for (final daily in state.dailies)
            TickRow(
              text: daily.text,
              note: 'Your own, every day',
              done: state.isDailyDone(daily),
              onTap: () => viewModel.toggleDaily(daily),
              trailing: _DeleteButton(
                text: daily.text,
                onTap: () => _delete(context, viewModel, daily),
              ),
            ),
        ]),
        QuickAddField(hint: 'Add one for every day', onAdd: viewModel.addDaily),
      ],
    );
  }
}

/// To-dos that come up once. An open one comes back every day.
class ExtraCard extends StatelessWidget {
  const ExtraCard({super.key, required this.state, required this.viewModel});

  final TodayState state;
  final TodayViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final extras = state.extras;
    return AppCard(
      title: 'Extra to-do',
      trailing: extras.isEmpty
          ? null
          : HeadingLink(
              '${state.extrasDone} of ${extras.length} done',
              onTap: () => openSheet(
                context,
                (_, _) => const SheetContent(
                  title: 'Extra to-do',
                  child: _AllExtras(),
                ),
              ),
            ),
      onAdd: () => openAddSheet(
        context,
        title: 'Add an extra to-do',
        hint: 'Salon, groceries, a call...',
        note: 'It stays until you tick it off or delete it.',
        onAdd: viewModel.addExtra,
      ),
      addLabel: 'Add an extra to-do',
      hasRoomForAdd: true,
      child: extras.isEmpty
          ? const _BesidePlus(
              'Things that come up once. Each one stays until you tick it off.',
            )
          : RowsBesidePlus([
              for (final extra in extras)
                TickRow(
                  key: ValueKey(extra.id),
                  text: extra.text,
                  done: extra.isDone,
                  onTap: () => viewModel.toggleExtra(extra),
                ),
            ]),
    );
  }
}

class _BesidePlus extends StatelessWidget {
  const _BesidePlus(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      right: PlusButton.size + AppSpace.m,
      bottom: AppSpace.m,
    ),
    child: EmptyText(text),
  );
}

class _AllExtras extends ConsumerWidget {
  const _AllExtras();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<ExtraTodo> extras = ref.watch(todayViewModelProvider).extras;
    final viewModel = ref.read(todayViewModelProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.m,
      children: [
        QuickAddField(hint: 'Add an extra to-do', onAdd: viewModel.addExtra),
        RowList([
          for (final extra in extras)
            TickRow(
              text: extra.text,
              done: extra.isDone,
              onTap: () => viewModel.toggleExtra(extra),
              trailing: _DeleteButton(
                text: extra.text,
                onTap: () => viewModel.deleteExtra(extra),
              ),
            ),
        ]),
      ],
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: 'Delete $text',
    iconSize: 18,
    icon: const Icon(Icons.close),
  );
}
