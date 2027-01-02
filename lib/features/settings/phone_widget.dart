import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/phone_widget_controller.dart';
import '../../app/sync_controller.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/models/sync_state.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/list_widgets.dart';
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

    return ListRow(
      'iPhone widget and calendar',
      sub: isOn
          ? "On. It shows today's to-dos and keeps your calendars the same."
          : isSynced
          ? "Today's to-dos on your Home Screen, and your plans in Apple "
                'Calendar.'
          : 'Sign in first. It gets its data from your account.',
      trailing: OutlinedButton(
        onPressed: isOn
            ? () => _openSteps(context)
            : isSynced
            ? () => _setUp(context, ref)
            : null,
        child: Text(isOn ? 'Show the steps' : 'Set up'),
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
        title: 'iPhone widget and calendar',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              '1. Copy the script here. With the same Apple Account, you can '
              'paste it on your iPhone a moment later.\n'
              '2. In Scriptable on the iPhone, tap +, paste it, and name it '
              'Sri OS.\n'
              '3. Add a Scriptable widget to the Home Screen, hold it, tap '
              'Edit Widget, and choose Sri OS as the script.\n'
              '4. For your plans in Apple Calendar, open the Calendar app, '
              'tap Calendars, then Add Calendar, and name it Sri OS. Then run '
              'the script once in Scriptable and allow full access.',
              style: AppText.small,
            ),
            Text(
              'Your plans and exams then appear in the calendar Sri OS. '
              'What you change or delete there also changes here, except '
              'repeating plans. Events from your other calendars show up in '
              'Calendar here, and you change them on the iPhone. The iPhone '
              'decides how often this runs, usually a few times an hour.',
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
            Text(
              'The script holds a secret key. Anyone who has it can read what '
              'the widget shows and your plans, tick off to-dos, and change '
              'plans, so keep it to yourself. Only you can read the events '
              'from your iPhone. Turning this off makes the key useless.',
              style: AppText.small,
            ),
            OutlinedButton(
              onPressed: () async {
                final confirmed = await confirmDelete(
                  sheetContext,
                  'The widget stops working on all your devices. To use it '
                  'again, you need a new script. The plans already in Apple '
                  'Calendar stay there.',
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
