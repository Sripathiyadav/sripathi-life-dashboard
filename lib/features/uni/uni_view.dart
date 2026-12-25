import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/uni_application.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/info_widgets.dart';
import '../../shared/widgets/open_close_header.dart';
import 'uni_details.dart';
import 'uni_view_model.dart';

/// University applications, with their status at uni-assist.
class UniView extends ConsumerWidget {
  const UniView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(uniViewModelProvider);
    final viewModel = ref.read(uniViewModelProvider.notifier);
    final half = (state.unis.length / 2).ceil();
    Widget card(UniApplication uni) => _UniCard(
      key: ValueKey(uni.id),
      uni: uni,
      daysLeft: state.daysLeft(uni),
      isOpen: state.isOpen(uni),
      onToggle: () => viewModel.toggleOpen(uni),
      details: UniDetails(uni: uni, today: state.today, viewModel: viewModel),
    );

    return AppPage(
      title: 'Uni',
      subtitle: 'Applications · deadlines · uni-assist',
      firstColumn: [
        QuickAddField(hint: 'Add a university...', onAdd: viewModel.add),
        if (state.unis.isEmpty)
          const EmptyState(
            emoji: '🎓',
            title: 'No universities yet',
            subtitle: 'What you add stays in this browser',
          ),
        for (final uni in state.unis.take(half)) card(uni),
      ],
      secondColumn: [for (final uni in state.unis.skip(half)) card(uni)],
    );
  }
}

class _UniCard extends StatelessWidget {
  const _UniCard({
    super.key,
    required this.uni,
    required this.daysLeft,
    required this.isOpen,
    required this.onToggle,
    required this.details,
  });

  final UniApplication uni;
  final int? daysLeft;
  final bool isOpen;
  final VoidCallback onToggle;
  final Widget details;

  @override
  Widget build(BuildContext context) {
    final daysLeft = this.daysLeft;
    return AppCard(
      barColor: Color(uni.status.color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          OpenCloseHeader(
            isOpen: isOpen,
            onTap: onToggle,
            leading: const Text('🎓', style: TextStyle(fontSize: 22)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(uni.university, style: AppText.strong),
                if (uni.program.isNotEmpty)
                  Text(uni.program, style: AppText.small),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Pill(uni.status.label, color: Color(uni.status.color)),
                    Pill(
                      'uni-assist: ${uni.uniAssist.label}',
                      color: Color(uni.uniAssist.color),
                    ),
                    if (daysLeft != null)
                      Text(
                        '${fullDate(uni.deadline)} · '
                        '${deadlineLabel(daysLeft)}',
                        style: AppText.small.copyWith(
                          color: daysLeft <= 14 ? AppColors.redLight : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (isOpen) details,
        ],
      ),
    );
  }
}
