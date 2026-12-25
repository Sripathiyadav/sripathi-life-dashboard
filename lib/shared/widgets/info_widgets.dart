import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme/app_theme.dart';
import 'app_card.dart';

/// Boxes of the same width and height, side by side.
class EqualRow extends StatelessWidget {
  const EqualRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [for (final child in children) Expanded(child: child)],
    ),
  );
}

/// A small label with a number below it.
class StatBox extends StatelessWidget {
  const StatBox({
    super.key,
    required this.label,
    required this.value,
    this.note,
    this.color = AppColors.text,
  });

  final String label;
  final String value;
  final String? note;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.cardLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SmallLabel(label),
          Text(value, style: AppText.number.copyWith(color: color)),
          if (note != null) Text(note, style: AppText.small),
        ],
      ),
    );
  }
}

/// A centred number with its caption below it.
class NumberCard extends StatelessWidget {
  const NumberCard({
    super.key,
    required this.value,
    required this.caption,
    required this.color,
    this.warning,
  });

  final String value;
  final String caption;
  final Color color;
  final String? warning;

  @override
  Widget build(BuildContext context) {
    final warning = this.warning;
    return AppCard(
      child: Column(
        spacing: 4,
        children: [
          Text(value, style: AppText.number.copyWith(color: color)),
          Text(caption, style: AppText.small, textAlign: TextAlign.center),
          if (warning != null)
            Text(
              warning,
              style: AppText.small.copyWith(color: AppColors.redLight),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

/// A small coloured pill.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color = AppColors.accent});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: AppText.small.copyWith(color: color, fontWeight: FontWeight.w500),
    ),
  );
}

/// The blue note with the stars.
class AstroNote extends StatelessWidget {
  const AstroNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.box),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border(
          left: BorderSide(
            color: AppColors.accent.withValues(alpha: 0.4),
            width: 3,
          ),
        ),
      ),
      child: Text(
        '✨ $text',
        style: AppText.small.copyWith(color: AppColors.textSoft, height: 1.6),
      ),
    ),
  );
}

/// Shown instead of an empty list.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  final String emoji;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(
      spacing: 6,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 36)),
        Text(title, style: AppText.strong),
        Text(subtitle, style: AppText.small, textAlign: TextAlign.center),
      ],
    ),
  );
}

class NotionLink extends StatelessWidget {
  const NotionLink({super.key, required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () => launchUrl(Uri.parse(url)),
      style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
      icon: const Text('📓'),
      label: Text(label),
    ),
  );
}
