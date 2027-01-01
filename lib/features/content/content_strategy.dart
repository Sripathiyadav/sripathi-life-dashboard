import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/catalogue/content_plan.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_page.dart';

/// The Strategy tab: text to read, nothing to change.
class ContentStrategy extends StatelessWidget {
  const ContentStrategy({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = AppText.body.copyWith(color: AppColors.textMuted);
    Widget card(String title, List<Widget> lines) => AppCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpace.s,
        children: lines,
      ),
    );
    return PageColumns([
      PageColumn([
        card('Account setup', [
          for (final step in accountChecklist) Text(step, style: AppText.body),
        ]),
      ]),
      PageColumn([
        card('${contentPillars.length} topics, a new one each week', [
          for (final pillar in contentPillars) ...[
            Text(pillar.label, style: AppText.strong),
            for (final example in pillar.examples) Text(example, style: muted),
            const SizedBox(height: AppSpace.xs),
          ],
        ]),
      ]),
      PageColumn([
        card('Hashtags', [
          for (final group in hashtags.entries) ...[
            Text(group.key, style: AppText.strong),
            Text(group.value, style: muted),
          ],
          Text(
            "Mix 5 to 6 niche ones and 2 to 3 broad ones. Don't use 30, it "
            'looks like spam.',
            style: AppText.small,
          ),
        ]),
      ]),
    ]);
  }
}
