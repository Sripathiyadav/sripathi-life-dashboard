import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/phone_widget_controller.dart';
import '../../app/sync_controller.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/models/sync_state.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/home_widget.dart';
import '../../shared/widgets/sheet.dart';

/// The script for the Scriptable app, without the key.
final _scriptProvider = FutureProvider<String>(
  (ref) => rootBundle.loadString('assets/phone_widget/sri-os-widget.js'),
);

/// Sets up the widget for the Home Screen of the iPhone.
class PhoneWidget extends ConsumerWidget {
  const PhoneWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSynced =
        ref.watch(syncControllerProvider).status == SyncStatus.synced;
    final isOn = ref.watch(phoneWidgetControllerProvider) != null;

    return HomeWidget(
      title: 'iPhone widget',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: GlanceText(
              isOn
                  ? 'On. It shows today\'s to-dos: your main task, extra to-dos and '
                        'habits.'
                  : isSynced
                  ? 'Shows today\'s to-dos on your Home Screen, with the extra '
                        'ones.'
                  : 'Sign in under Sync first. The widget gets its data from '
                        'your account.',
            ),
          ),
          FilledButton(
            onPressed: isOn
                ? () => _openSteps(context)
                : isSynced
                ? () => _setUp(context, ref)
                : null,
            child: Text(isOn ? 'Show the steps' : 'Set up'),
          ),
        ],
      ),
    );
  }

  Future<void> _setUp(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final isDone = await ref
        .read(phoneWidgetControllerProvider.notifier)
        .setUp();
    if (!isDone) {
      _say(messenger, 'That did not work. Try again in a moment.');
    } else if (context.mounted) {
      _openSteps(context);
    }
  }

  void _openSteps(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    openSheet(context, (sheetContext, ref) {
      final key = ref.watch(phoneWidgetControllerProvider);
      if (key == null) return null;
      final script = ref.watch(_scriptProvider).valueOrNull;
      return SheetContent(
        title: 'iPhone widget',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const Text(
              '1. Copy the script here. With the same Apple Account, you can '
              'paste it on your iPhone a moment later.\n'
              '2. In Scriptable on the iPhone, tap +, paste it, and name it '
              'Sri OS.\n'
              '3. Add a Scriptable widget to the Home Screen, hold it, tap '
              'Edit Widget, and choose Sri OS as the script.',
              style: AppText.small,
            ),
            FilledButton(
              onPressed: script == null
                  ? null
                  : () {
                      // Without waiting, or Safari would not allow it.
                      Clipboard.setData(
                        ClipboardData(
                          text: script.replaceFirst('WIDGET_KEY', key),
                        ),
                      );
                      _say(messenger, 'Copied. Now paste it in Scriptable.');
                    },
              child: const Text('Copy the script'),
            ),
            const Text(
              'The script holds a secret key. Anyone who has it can read what '
              'the widget shows and tick off your to-dos, so keep it to '
              'yourself. Turning the widget off makes the key useless.',
              style: AppText.small,
            ),
            OutlinedButton(
              onPressed: () async {
                final confirmed = await confirmDelete(
                  sheetContext,
                  'The widget stops working on all your devices. To use it '
                  'again, you need a new script.',
                  action: 'Turn off',
                );
                if (!confirmed) return;
                final isDone = await ref
                    .read(phoneWidgetControllerProvider.notifier)
                    .turnOff();
                if (!isDone) {
                  _say(messenger, 'That did not work. Try again.');
                }
              },
              child: const Text('Turn off'),
            ),
          ],
        ),
      );
    });
  }

  static void _say(ScaffoldMessengerState messenger, String text) =>
      messenger.showSnackBar(SnackBar(content: Text(text)));
}
