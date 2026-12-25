import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/info_widgets.dart';
import 'settings_view_model.dart';

/// Backup, restore and reset.
class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewModelProvider);
    final viewModel = ref.read(settingsViewModelProvider.notifier);

    return AppPage(
      title: 'Settings',
      subtitle: 'Backup · restore · data',
      firstColumn: [
        AppCard(
          barColor: AppColors.accent,
          child: Text(
            'Why backup matters: all your data lives in this browser. If you '
            "clear browser data or switch devices, it's gone. Export weekly "
            'as insurance.',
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
        _ActionCard(
          label: 'Backup data',
          text:
              'Downloads a JSON file with all your XP, habits, exams, '
              'projects, content, goals, plans and reviews. Save it to Google '
              'Drive or your phone.',
          button: FilledButton(
            onPressed: () => _run(context, viewModel.exportBackup),
            child: const Text('📥 Export backup JSON'),
          ),
        ),
        _ActionCard(
          label: 'Restore from backup',
          text:
              'Upload a previously exported JSON file. It replaces what is '
              'here now.',
          button: OutlinedButton(
            onPressed: () => _run(context, viewModel.importBackup),
            child: const Text('📤 Import backup JSON'),
          ),
        ),
        _ActionCard(
          label: 'Danger zone',
          text: 'Wipes all data. Export a backup first.',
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
