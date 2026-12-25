import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/money.dart';
import '../../domain/rules/money_rules.dart';
import '../../domain/rules/review_rules.dart';
import '../../shared/widgets/form_widgets.dart';
import 'money_view_model.dart';

/// One person's share of a bill: how much it is and what came back.
class ShareDetails extends StatelessWidget {
  const ShareDetails({
    super.key,
    required this.title,
    required this.share,
    required this.viewModel,
  });

  /// The person, or what the bill was for.
  final String title;
  final MoneyShare share;
  final MoneyViewModel viewModel;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.raised,
      borderRadius: BorderRadius.circular(AppRadius.box),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(child: Text(title, style: AppText.body)),
            Text(
              share.isSettled ? 'paid back' : 'owes ${euros(share.left)}',
              style: AppText.small.copyWith(
                color: share.isSettled
                    ? AppColors.greenLight
                    : AppColors.amberLight,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 8,
          children: [
            Expanded(
              child: Labelled(
                label: 'Share',
                child: AppTextField(
                  name: 'Share of $title',
                  initialValue: numberText(share.amount),
                  numbersOnly: true,
                  onChanged: (text) => viewModel.setShareAmount(share, text),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Labelled(
                label: share.paidBack == 0
                    ? 'Got a part back?'
                    : 'Got ${euros(share.paidBack)} back so far',
                child: QuickAddField(
                  hint: 'Amount',
                  onAdd: (text) => viewModel.addPayback(share, text),
                ),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: () => viewModel.toggleSettled(share),
            child: Text(
              share.isSettled ? 'Not paid back after all' : 'All paid back',
            ),
          ),
        ),
      ],
    ),
  );
}
