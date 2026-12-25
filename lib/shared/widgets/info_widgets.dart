import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme/app_theme.dart';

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
