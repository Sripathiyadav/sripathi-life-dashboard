import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/uni_application.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/list_widgets.dart';
import '../../shared/widgets/sheet.dart';
import 'uni_details.dart';
import 'uni_view_model.dart';

/// University applications, with their status at uni-assist.
class UniView extends ConsumerWidget {
  const UniView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(uniViewModelProvider);
    final viewModel = ref.read(uniViewModelProvider.notifier);

    final unis = state.unis;
    final days = state.daysToNext;
    return AppPage(
      title: 'Uni',
      subtitle: 'Applications, deadlines and uni-assist',
      children: [
        StatsCard([
          Stat(
            'Deadline',
            days == null ? '–' : '$days',
            days == null
                ? 'none open'
                : '${days == 1 ? 'day' : 'days'} to the next',
          ),
          Stat('Submitted', '${state.submitted}', 'of ${unis.length}'),
          Stat('Admitted', '${state.admitted}', 'so far'),
        ]),
        AppCard(
          title: 'Applications',
          end: unis.isEmpty
              ? ''
              : '${unis.length} '
                    '${unis.length == 1 ? 'university' : 'universities'}',
          onAdd: () => openAddSheet(
            context,
            title: 'Add a university',
            hint: 'Name of the university',
            note: 'Then fill in the details.',
            onAdd: (name) {
              final id = viewModel.add(name);
              if (id != null) openUni(context, id);
            },
          ),
          addLabel: 'Add a university',
          child: _Applications(state),
        ),
      ],
    );
  }
}

/// A table on a wide screen, and a list on a phone.
class _Applications extends StatelessWidget {
  const _Applications(this.state);

  final UniState state;

  /// From here on a deadline is red.
  static const _soon = 14;

  Cell _deadline(UniApplication uni) {
    final days = state.daysLeft(uni);
    if (days != null) {
      return (
        '${shortDate(uni.deadline)}, ${deadlineLabel(days)}',
        days <= _soon ? AppColors.red : null,
      );
    }
    return (
      uni.status.isDecided
          ? 'Done'
          : uni.deadline.isEmpty
          ? 'No date yet'
          : fullDate(uni.deadline),
      null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final unis = state.unis;
    if (unis.isEmpty) {
      return const EmptyText(
        'No university yet. Add one, and keep its status, deadline and '
        'requirements here.',
      );
    }
    if (!AppPage.isWide(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, uni) in unis.indexed)
            DecoratedBox(
              decoration: BoxDecoration(
                border: i == 0
                    ? null
                    : Border(top: BorderSide(color: AppColors.line)),
              ),
              child: _PhoneRow(
                uni: uni,
                deadline: _deadline(uni),
                onTap: () => openUni(context, uni.id),
              ),
            ),
        ],
      );
    }
    return AppTable(
      columns: const {
        'University': 7,
        'Programme': 8,
        'Status': 4,
        'uni-assist': 6,
        'Deadline': 6,
      },
      rows: [
        for (final uni in unis)
          [
            (uni.university, null),
            (uni.program, null),
            (uni.status.label, toneColor(uni.status.tone)),
            (uni.uniAssist.label, toneColor(uni.uniAssist.tone)),
            _deadline(uni),
          ],
      ],
      onTap: (i) => openUni(context, unis[i].id),
    );
  }
}

class _PhoneRow extends StatelessWidget {
  const _PhoneRow({
    required this.uni,
    required this.deadline,
    required this.onTap,
  });

  final UniApplication uni;
  final Cell deadline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (date, dateColor) = deadline;
    Widget line(String start, TextStyle style, String end, Color? endColor) =>
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.m,
          children: [
            Expanded(flex: 3, child: Text(start, style: style)),
            Flexible(
              flex: 2,
              child: Text(
                end,
                textAlign: TextAlign.end,
                style: AppText.small.copyWith(color: endColor),
              ),
            ),
          ],
        );
    return Tappable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 3,
          children: [
            line(
              uni.university,
              AppText.strong,
              uni.status.label,
              toneColor(uni.status.tone),
            ),
            if (uni.program.isNotEmpty) Text(uni.program, style: AppText.small),
            line(
              uni.uniAssist == UniAssistStatus.notNeeded || uni.status.isDecided
                  ? ''
                  : 'uni-assist: ${uni.uniAssist.label}',
              AppText.small,
              date,
              dateColor,
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows one application.
void openUni(BuildContext context, int id) => openSheet(context, (_, ref) {
  final state = ref.watch(uniViewModelProvider);
  final uni = state.unis.where((uni) => uni.id == id).firstOrNull;
  return uni == null
      ? null
      : SheetContent(
          title: uni.university,
          child: UniDetails(
            uni: uni,
            today: state.today,
            viewModel: ref.read(uniViewModelProvider.notifier),
          ),
        );
});
