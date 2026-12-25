import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// The frame of every page: a scrolling column, as wide as a phone.
class AppPage extends StatelessWidget {
  const AppPage({super.key, this.title, this.subtitle, required this.children});

  final String? title;
  final String? subtitle;
  final List<Widget> children;

  static const maxWidth = 512.0;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final subtitle = this.subtitle;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (title != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(title, style: AppText.title),
                        ),
                        if (subtitle != null)
                          Text(subtitle, style: AppText.small),
                      ],
                    ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
