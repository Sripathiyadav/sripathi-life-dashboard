import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/sync_controller.dart';
import '../../app/theme/app_theme.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'phone_widget.dart';
import 'settings_view_model.dart';
import 'sync_widget.dart';

/// Backup, restore, reminder and reset.
class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewModelProvider);
    final viewModel = ref.read(settingsViewModelProvider.notifier);
    final isSynced = ref.watch(syncControllerProvider).isShared;

    return AppPage(
      title: 'Settings',
      subtitle: 'Backup · restore · reminder · data',
      fillsWidth: true,
      firstColumn: [
        WidgetGrid([
          const Spot.medium(SyncWidget()),
          const Spot.medium(PhoneWidget()),
          Spot.medium(
            _ActionWidget(
              title: 'Backup data',
              text:
                  'Everything in one file, also money, jobs and uni. Keep it '
                  'somewhere private.',
              button: FilledButton(
                onPressed: () => _run(context, viewModel.exportBackup),
                child: const Text('Export backup JSON'),
              ),
            ),
          ),
          Spot.medium(
            _ActionWidget(
              title: 'Restore from backup',
              text:
                  'A backup replaces what is here now. A file with new items '
                  'only adds them.',
              button: OutlinedButton(
                onPressed: () => _run(context, viewModel.importBackup),
                child: const Text('Import backup JSON'),
              ),
            ),
          ),
          Spot.small(
            NumberWidget(
              title: 'Reminder',
              value: state.reminder.isOn ? state.reminder.time : 'Off',
              caption: 'tap to change',
              onTap: () => openSheet(
                context,
                (_, ref) => SheetContent(
                  title: 'Daily reminder',
                  child: _ReminderDetails(
                    state: ref.watch(settingsViewModelProvider),
                    onToggle: () => _run(context, viewModel.toggleReminder),
                    onTime: viewModel.setReminderTime,
                    onTest: () =>
                        _run(context, () async => viewModel.testReminder()),
                  ),
                ),
              ),
            ),
          ),
          Spot.small(
            NumberWidget(
              title: 'Saved here',
              value: '${state.totalXp}',
              caption: 'XP · ${state.streak} day streak',
            ),
          ),
          Spot.medium(
            HomeWidget(
              title: 'Why backup matters',
              child: GlanceText(
                isSynced
                    ? 'Your data is on this device and in your account. A '
                          'backup still helps when something is deleted by '
                          'mistake.'
                    : 'All your data lives in this browser. Clear the browser '
                          "data and it's gone. Export weekly as insurance.",
              ),
            ),
          ),
          Spot.medium(
            _ActionWidget(
              title: 'Danger zone',
              text: isSynced
                  ? 'Wipes all data, also on your other devices. To clear only '
                        'this one, sign out first.'
                  : 'Wipes all data. Export a backup first.',
              tint: AppColors.red.withValues(alpha: 0.10),
              button: OutlinedButton(
                onPressed: () async {
                  final confirmed = await confirmDelete(
                    context,
                    'This will delete ALL your data — XP, streaks, exams, '
                    'everything. Are you sure?',
                  );
                  if (confirmed) await viewModel.resetEverything();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.redLight,
                  side: BorderSide(color: AppColors.red.withValues(alpha: 0.5)),
                ),
                child: const Text('Reset all data'),
              ),
            ),
          ),
        ]),
      ],
    );
  }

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
              ? 'Tells you once a day which habits are still open. It only '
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

class _ActionWidget extends StatelessWidget {
  const _ActionWidget({
    required this.title,
    required this.text,
    required this.button,
    this.tint,
  });

  final String title;
  final String text;
  final Widget button;
  final Color? tint;

  @override
  Widget build(BuildContext context) => HomeWidget(
    title: title,
    tint: tint,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: GlanceText(text)),
        button,
      ],
    ),
  );
}
