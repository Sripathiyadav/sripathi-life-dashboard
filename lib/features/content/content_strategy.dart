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
    final muted = AppText.small.copyWith(color: AppColors.textMuted);
    final cards = [
      AppCard(
        label: 'Account setup checklist',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            for (final step in accountChecklist) Text('• $step', style: muted),
          ],
        ),
      ),
      AppCard(
        label: '${contentPillars.length} content pillars — rotate weekly',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            for (final pillar in contentPillars) ...[
              Text(
                pillar.label,
                style: AppText.strong.copyWith(color: Color(pillar.color)),
              ),
              for (final example in pillar.examples)
                Text('• $example', style: muted),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
      AppCard(
        label: 'Hashtag strategy',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            for (final group in hashtags.entries)
              Text('${group.key}: ${group.value}', style: muted),
            const Text(
              "Mix 5–6 niche + 2–3 broad. Don't use 30 — it looks like spam.",
              style: AppText.small,
            ),
          ],
        ),
      ),
    ];
    return AppPage.isWide(context)
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [for (final card in cards) Expanded(child: card)],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: cards,
          );
  }
}
