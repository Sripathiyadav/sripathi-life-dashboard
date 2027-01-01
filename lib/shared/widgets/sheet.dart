import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import 'app_page.dart';
import 'form_widgets.dart';

/// What a sheet shows: its title and everything below it.
class SheetContent {
  const SheetContent({required this.title, required this.child});

  final String title;
  final Widget child;
}

/// Opens what is behind a widget: from the bottom on a phone, in the middle on
/// a wide screen. [content] is built again on every change of what it watches.
/// The sheet closes by itself when it returns null, such as after a delete.
Future<void> openSheet(
  BuildContext context,
  SheetContent? Function(BuildContext context, WidgetRef ref) content,
) {
  final sheet = _Sheet(content);
  return AppPage.isWide(context)
      ? showDialog(
          context: context,
          builder: (_) => Dialog(
            backgroundColor: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
              side: BorderSide(color: AppColors.line),
            ),
            constraints: const BoxConstraints(maxWidth: 580),
            child: sheet,
          ),
        )
      : showModalBottomSheet(
          context: context,
          backgroundColor: AppColors.card,
          useRootNavigator: true,
          isScrollControlled: true,
          useSafeArea: true,
          constraints: const BoxConstraints(maxWidth: 620),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.card),
            ),
          ),
          builder: (context) => Padding(
            // Stays above the keyboard.
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: sheet,
          ),
        );
}

/// [openSheet] for one item of a page that may not be on screen: [before] tells
/// the view model of [provider] which one, and [after] runs when it is closed.
Future<void> openSheetOf<V extends AutoDisposeNotifier<S>, S>(
  BuildContext context,
  AutoDisposeNotifierProvider<V, S> provider,
  SheetContent? Function(WidgetRef ref) content, {
  required void Function(V viewModel) before,
  void Function(V viewModel)? after,
}) async {
  // Keeps the view model, which else goes away together with its page.
  final page = ProviderScope.containerOf(
    context,
    listen: false,
  ).listen(provider, (_, _) {});
  final viewModel = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(provider.notifier);
  before(viewModel);
  await openSheet(context, (_, ref) => content(ref));
  after?.call(viewModel);
  page.close();
}

class _Sheet extends ConsumerStatefulWidget {
  const _Sheet(this.content);

  final SheetContent? Function(BuildContext context, WidgetRef ref) content;

  @override
  ConsumerState<_Sheet> createState() => _SheetState();
}

class _SheetState extends ConsumerState<_Sheet> {
  /// Stays on screen while the sheet slides away.
  SheetContent? _last;
  var _closing = false;

  @override
  Widget build(BuildContext context) {
    final content = _closing ? null : widget.content(context, ref);
    if (content != null) {
      _last = content;
    } else if (!_closing) {
      _closing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // It may already be on its way out.
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          Navigator.pop(context);
        }
      });
    }
    final shown = _last;
    if (shown == null) return const SizedBox();
    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(21, 13, 13, 5),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(shown.title, style: AppText.title),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Close',
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(21, 8, 21, 21),
              child: shown.child,
            ),
          ),
        ],
      ),
    );
  }
}

/// A sheet with one field, to add something by its name. It closes once it is
/// added. [note] says what happens with it.
Future<void> openAddSheet(
  BuildContext context, {
  required String title,
  required String hint,
  String note = '',
  required ValueChanged<String> onAdd,
}) => openSheet(
  context,
  (sheet, _) => SheetContent(
    title: title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.m,
      children: [
        QuickAddField(
          hint: hint,
          autofocus: true,
          onAdd: (text) {
            if (text.trim().isEmpty) return;
            Navigator.pop(sheet);
            onAdd(text);
          },
        ),
        if (note.isNotEmpty) Text(note, style: AppText.small),
      ],
    ),
  ),
);
