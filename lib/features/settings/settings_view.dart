import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/sync_controller.dart';
import '../../app/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/info_widgets.dart';
import 'settings_view_model.dart';
import 'sync_card.dart';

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
      firstColumn: [
        AppCard(
          barColor: AppColors.accent,
          child: Text(
            isSynced
                ? 'Your data is on this device and in your account. A backup '
                      'file still helps when something is deleted by mistake.'
                : 'Why backup matters: all your data lives in this browser. If '
                      "you clear browser data or switch devices, it's gone. "
                      'Export weekly as insurance.',
            style: AppText.small.copyWith(
              color: AppColors.textMuted,
              height: 1.6,
            ),
          ),
        ),
        EqualRow(
          children: [
            NumberCard(
              value: '${state.totalXp}',
              caption: 'total XP',
              color: AppColors.accentLight,
            ),
            NumberCard(
              value: '${state.streak}🔥',
              caption: 'day streak',
              color: AppColors.amberLight,
            ),
          ],
        ),
        const SyncCard(),
        _ActionCard(
          label: 'Backup data',
          text:
              'Downloads a JSON file with everything in Sri OS, also your '
              'loan, job and uni entries. Keep it somewhere private.',
          button: FilledButton(
            onPressed: () => _run(context, viewModel.exportBackup),
            child: const Text('📥 Export backup JSON'),
          ),
        ),
        _ActionCard(
          label: 'Restore from backup',
          text:
              'Upload a previously exported JSON file. What is in the file '
              'replaces what is here now.',
          button: OutlinedButton(
            onPressed: () => _run(context, viewModel.importBackup),
            child: const Text('📤 Import backup JSON'),
          ),
        ),
      ],
      secondColumn: [
        _ReminderCard(
          state: state,
          onToggle: () => _run(context, viewModel.toggleReminder),
          onTime: viewModel.setReminderTime,
          onTest: () => _run(context, () async => viewModel.testReminder()),
        ),
        _ActionCard(
          label: 'Danger zone',
          text: isSynced
              ? 'Wipes all data, also on your other devices. Export a backup '
                    'first. To clear only this device, sign out before.'
              : 'Wipes all data. Export a backup first.',
          barColor: AppColors.red,
          button: OutlinedButton(
            onPressed: () async {
              final confirmed = await confirmDelete(
                context,
                '⚠️ This will delete ALL your data — XP, streaks, exams, '
                'everything. Are you sure?',
              );
              if (confirmed) await viewModel.resetEverything();
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.redLight,
              side: BorderSide(color: AppColors.red.withValues(alpha: 0.5)),
            ),
            child: const Text('🗑️ Reset all data'),
          ),
        ),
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
class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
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
    return AppCard(
      label: '🔔 Daily reminder',
      child: Column(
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
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.label,
    required this.text,
    required this.button,
    this.barColor,
  });

  final String label;
  final String text;
  final Widget button;
  final Color? barColor;

  @override
  Widget build(BuildContext context) => AppCard(
    label: label,
    barColor: barColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(text, style: AppText.small),
        button,
      ],
    ),
  );
}
