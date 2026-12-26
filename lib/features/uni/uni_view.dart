import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/uni_application.dart';
import '../../domain/rules/dates.dart';
import '../../shared/widgets/app_page.dart';
import '../../shared/widgets/home_widget.dart';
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

    return AppPage(
      title: 'Uni',
      subtitle: 'Applications · deadlines · uni-assist',
      fillsWidth: true,
      firstColumn: [
        WidgetGrid([
          Spot.medium(
            AddWidget(
              title: 'New university',
              text: 'Type the name, then fill in the details.',
              hint: 'Add a university...',
              onAdd: (name) {
                final id = viewModel.add(name);
                if (id != null) openUni(context, id);
              },
            ),
          ),
          for (final uni in state.unis)
            Spot.medium(
              _UniWidget(
                key: ValueKey(uni.id),
                uni: uni,
                daysLeft: state.daysLeft(uni),
                onTap: () => openUni(context, uni.id),
              ),
            ),
        ]),
      ],
    );
  }
}

class _UniWidget extends StatelessWidget {
  const _UniWidget({
    super.key,
    required this.uni,
    required this.daysLeft,
    required this.onTap,
  });

  final UniApplication uni;
  final int? daysLeft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final daysLeft = this.daysLeft;
    return ItemWidget(
      onTap: onTap,
      faded: uni.status.isDecided,
      title: uni.university,
      lines: [
        if (uni.program.isNotEmpty) (uni.program, null),
        (uni.status.label, toneColor(uni.status.tone)),
        if (daysLeft != null)
          (
            '${fullDate(uni.deadline)} · ${deadlineLabel(daysLeft)}',
            daysLeft <= 14 ? AppColors.redLight : null,
          )
        else if (uni.deadline.isNotEmpty)
          ('Deadline ${fullDate(uni.deadline)}', null),
        if (uni.uniAssist != UniAssistStatus.notNeeded && !uni.status.isDecided)
          ('uni-assist: ${uni.uniAssist.label}', toneColor(uni.uniAssist.tone)),
      ],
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
