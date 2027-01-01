import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme/app_theme.dart';

/// Fields of the same width, side by side.
class EqualRow extends StatelessWidget {
  const EqualRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s,
      children: [for (final child in children) Expanded(child: child)],
    ),
  );
}

/// Opens the page in Notion.
class NotionButton extends StatelessWidget {
  const NotionButton(this.url, {super.key});

  final String url;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: () => launchUrl(Uri.parse(url)),
    child: const Text('Open in Notion'),
  );
}
