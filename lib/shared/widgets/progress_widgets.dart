import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/rules/xp_rules.dart';

/// A thin bar, filled to [percent] (0 to 100).
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) => Semantics(
    value: '$percent%',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: ColoredBox(
        color: AppColors.track,
        child: SizedBox(
          height: 5,
          child: TweenAnimationBuilder(
            tween: Tween<double>(end: percent.clamp(0, 100) / 100),
            duration: const Duration(milliseconds: 500),
            builder: (context, value, _) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.accentFill,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A [ProgressBar] with "current / max unit" and the percentage above it.
class AmountBar extends StatelessWidget {
  const AmountBar({
    super.key,
    required this.current,
    required this.max,
    required this.unit,
  });

  final num current;
  final num max;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final percent = percentOf(current, max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s,
      children: [
        SpacedText('$current of $max $unit', '$percent%'),
        ProgressBar(percent: percent),
      ],
    );
  }
}

/// Two small texts, one at each end of the line.
class SpacedText extends StatelessWidget {
  const SpacedText(this.start, this.end, {super.key});

  final String start;
  final String end;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpace.s,
    children: [
      Expanded(child: Text(start, style: AppText.small)),
      Text(end, style: AppText.small),
    ],
  );
}
