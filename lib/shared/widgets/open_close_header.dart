import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// The top of a card that opens and closes when it is tapped.
class OpenCloseHeader extends StatelessWidget {
  const OpenCloseHeader({
    super.key,
    required this.isOpen,
    required this.onTap,
    required this.leading,
    required this.child,
  });

  final bool isOpen;
  final VoidCallback onTap;
  final Widget leading;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      expanded: isOpen,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          spacing: 12,
          children: [
            leading,
            Expanded(child: child),
            Icon(
              isOpen ? Icons.expand_less : Icons.expand_more,
              color: AppColors.textFaint,
            ),
          ],
        ),
      ),
    ),
  );
}
