import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/sync_controller.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/models/sync_state.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/info_widgets.dart';
import 'settings_view_model.dart';

/// Login, and whether this device is up to date.
class SyncCard extends ConsumerWidget {
  const SyncCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(syncControllerProvider);
    final controller = ref.read(syncControllerProvider.notifier);
    final here = sync.here;
    final account = sync.account;

    return AppCard(
      label: '☁️ Sync',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(_text(sync), style: AppText.small),
          if (sync.status == SyncStatus.signedOut)
            FilledButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final message = await controller.signIn();
                if (message != null) {
                  messenger.showSnackBar(SnackBar(content: Text(message)));
                }
              },
              child: const Text('Sign in with Google'),
            ),
          if (here != null && account != null)
            EqualRow(
              children: [
                _Choice(
                  title: 'This device',
                  progress: here,
                  onKeep: () => _choose(context, ref, keepThisDevice: true),
                ),
                _Choice(
                  title: 'Your account',
                  progress: account,
                  onKeep: () => _choose(context, ref, keepThisDevice: false),
                ),
              ],
            ),
          if (sync.isSignedIn)
            OutlinedButton(
              onPressed: controller.signOut,
              child: const Text('Sign out'),
            ),
        ],
      ),
    );
  }

  static String _text(SyncState sync) => switch (sync.status) {
    SyncStatus.notSetUp =>
      'Sync is not set up yet. Everything stays in this browser.',
    SyncStatus.starting => 'Starting…',
    SyncStatus.signedOut =>
      'Sign in to see the same data on all your devices. You stay signed in, '
          'and only your account can open it.',
    SyncStatus.needsChoice =>
      'This device and your account both have progress. Which one do you want '
          'to keep on all devices? The other one is replaced.',
    SyncStatus.syncing => '🔄 Syncing · ${sync.email}',
    SyncStatus.synced => '✅ Up to date · ${sync.email}',
    SyncStatus.offline =>
      '📴 No connection. Your changes are safe on this device and are sent '
          'later.',
    SyncStatus.denied =>
      '❌ ${sync.email} may not open this Sri OS. Sign out and use your own '
          'account.',
    SyncStatus.failed =>
      '⚠️ Sync has a problem and keeps trying. Your changes are safe on this '
          'device.',
  };

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref, {
    required bool keepThisDevice,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(syncControllerProvider.notifier);
    if (keepThisDevice) {
      final confirmed = await confirmDelete(
        context,
        'The progress in your account is replaced by the one on this device, '
        'on all your devices. Are you sure?',
        action: 'Replace',
      );
      if (!confirmed) return;
    } else {
      final settings = ref.read(settingsViewModelProvider.notifier);
      if (!await settings.saveBackup()) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('❌ Nothing changed: the backup could not be saved.'),
          ),
        );
        return;
      }
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            '✅ The old progress of this device is in your downloads.',
          ),
        ),
      );
    }
    await controller.choose(keepThisDevice: keepThisDevice);
  }
}

/// One of the two copies to choose from.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.progress,
    required this.onKeep,
  });

  final String title;
  final ProgressSummary progress;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Expanded(
        child: StatBox(
          label: title,
          value: '${progress.totalXp} XP',
          note: progress.lastActive.isEmpty
              ? '${progress.streak}🔥'
              : '${progress.streak}🔥 · last used ${progress.lastActive}',
        ),
      ),
      FilledButton(onPressed: onKeep, child: const Text('Keep this')),
    ],
  );
}
