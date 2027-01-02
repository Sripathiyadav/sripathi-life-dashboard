import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/sync_controller.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/models/appearance.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'phone_widget.dart';
import 'settings_view_model.dart';
import 'sync_widget.dart';

/// The look, sync, the widget, the reminder, backup and reset.
class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewModelProvider);
    final viewModel = ref.read(settingsViewModelProvider.notifier);
    final isSynced = ref.watch(syncControllerProvider).isShared;

    return AppPage(
      title: 'Settings',
      subtitle: 'Look, sync, reminder and backup',
      children: [
        PageColumns([
          PageColumn([
            AppCard(
              title: 'Light or dark mode',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpace.m,
                children: [
                  PillGroup(
                    options: {
                      for (final look in Appearance.values) look: look.label,
                    },
                    selected: state.appearance,
                    onSelect: viewModel.setAppearance,
                  ),
                  Text(
                    'Automatic follows your Mac or iPhone. Each device keeps '
                    'its own.',
                    style: AppText.small,
                  ),
                ],
              ),
            ),
            AppCard(
              title: 'This device',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpace.m,
                children: [
                  Text('Sync', style: AppText.body),
                  const SyncDetails(),
                  const PhoneWidget(),
                  ListRow(
                    'Daily reminder',
                    sub: state.reminder.isOn
                        ? 'Every day at ${state.reminder.time}'
                        : 'Off',
                    onTap: () => _openReminder(context, viewModel),
                    trailing: Switch(
                      value: state.reminder.isOn,
                      onChanged: state.canNotify
                          ? (_) => _run(context, viewModel.toggleReminder)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ]),
          PageColumn([
            AppCard(
              title: 'Backup',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpace.m,
                children: [
                  Text(
                    isSynced
                        ? 'Your data is on this device and in your account. A '
                              'backup still helps when something is deleted '
                              'by mistake. It holds everything, also money, '
                              'jobs and journal, so keep it private.'
                        : 'All your data lives in this browser. When its data '
                              'is cleared, everything is gone, so export a '
                              'backup every week. It holds everything, so '
                              'keep it private.',
                    style: AppText.small,
                  ),
                  EqualRow(
                    children: [
                      FilledButton(
                        onPressed: () => _run(context, viewModel.exportBackup),
                        child: const Text('Export'),
                      ),
                      OutlinedButton(
                        onPressed: () => _run(context, viewModel.importBackup),
                        child: const Text('Import'),
                      ),
                    ],
                  ),
                  Text(
                    'Importing a backup replaces what is here now. A file '
                    'with new items only adds them.',
                    style: AppText.small,
                  ),
                ],
              ),
            ),
            AppCard(
              title: 'Saved here',
              child: RowList([
                ListRow('XP', end: '${state.totalXp}'),
                ListRow(
                  'Streak',
                  end: '${state.streak} ${state.streak == 1 ? 'day' : 'days'}',
                ),
              ]),
            ),
            AppCard(
              title: 'Delete everything',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpace.m,
                children: [
                  Text(
                    isSynced
                        ? 'Deletes all data, also on your other devices. To '
                              'clear only this one, sign out first.'
                        : 'Deletes all data. Export a backup first.',
                    style: AppText.small,
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      final confirmed = await confirmDelete(
                        context,
                        'This deletes all your data: XP, streak, exams, '
                        'journal, everything. Are you sure?',
                      );
                      if (confirmed) await viewModel.resetEverything();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.red,
                    ),
                    child: const Text('Reset all data'),
                  ),
                ],
              ),
            ),
          ]),
        ]),
      ],
    );
  }

  void _openReminder(BuildContext context, SettingsViewModel viewModel) =>
      openSheet(
        context,
        (_, ref) => SheetContent(
          title: 'Daily reminder',
          child: _ReminderDetails(
            state: ref.watch(settingsViewModelProvider),
            onToggle: () => _run(context, viewModel.toggleReminder),
            onTime: viewModel.setReminderTime,
            onTest: () => _run(context, () async => viewModel.testReminder()),
          ),
        ),
      );

  /// Runs [action] and shows the message it returns.
  Future<void> _run(
    BuildContext context,
    Future<String?> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await action();
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

/// The daily reminder of what is still open.
class _ReminderDetails extends StatelessWidget {
  const _ReminderDetails({
    required this.state,
    required this.onToggle,
    required this.onTime,
    required this.onTest,
  });

  final SettingsState state;
  final VoidCallback onToggle;
  final ValueChanged<String> onTime;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    final reminder = state.reminder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          state.canNotify
              ? 'Tells you once a day which to-dos are still open. It only '
                    'works while Sri OS is open in a tab.'
              : 'This browser has no notifications for web pages. On the '
                    'iPhone that needs a real app.',
          style: AppText.small,
        ),
        if (state.canNotify) ...[
          TimeField(
            name: 'Reminder time',
            value: reminder.time,
            onChanged: onTime,
          ),
          if (reminder.isOn)
            EqualRow(
              children: [
                OutlinedButton(
                  onPressed: onTest,
                  child: const Text('Send a test'),
                ),
                OutlinedButton(
                  onPressed: onToggle,
                  child: const Text('Turn off'),
                ),
              ],
            )
          else
            FilledButton(onPressed: onToggle, child: const Text('Turn on')),
        ],
      ],
    );
  }
}
