import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/rules/xp_rules.dart';

const _animation = Duration(milliseconds: 500);

/// A thin bar, filled to [percent] (0 to 100).
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.percent, required this.color});

  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(end: percent / 100),
    duration: _animation,
    builder: (context, value, _) => LinearProgressIndicator(
      value: value,
      minHeight: 6,
      color: color,
      backgroundColor: AppColors.track,
      borderRadius: BorderRadius.circular(3),
    ),
  );
}

/// A [ProgressBar] with "current / max XP" and the percentage above it.
class XpBar extends StatelessWidget {
  const XpBar({
    super.key,
    required this.current,
    required this.max,
    required this.color,
    this.unit = 'XP',
  });

  final num current;
  final num max;
  final Color color;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final percent = percentOf(current, max);
    return Column(
      spacing: 4,
      children: [
        SpacedText('$current / $max $unit', '$percent%'),
        ProgressBar(percent: percent, color: color),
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
    spacing: 8,
    children: [
      Expanded(child: Text(start, style: AppText.small)),
      Text(end, style: AppText.small),
    ],
  );
}

/// A ring filled to [percent], with the number or a tick inside.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.percent,
    required this.color,
    this.done = false,
  });

  final int percent;
  final Color color;
  final bool done;

  static const _size = 46.0;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        TweenAnimationBuilder(
          tween: Tween<double>(end: percent / 100),
          duration: _animation,
          builder: (context, value, _) => CircularProgressIndicator(
            value: value,
            strokeWidth: 5,
            strokeAlign: BorderSide.strokeAlignInside,
            strokeCap: StrokeCap.round,
            color: color,
            backgroundColor: AppColors.cardLine,
            constraints: const BoxConstraints.tightFor(
              width: _size,
              height: _size,
            ),
          ),
        ),
        if (done)
          Icon(Icons.check, size: 18, color: color, semanticLabel: 'Done')
        else
          Padding(
            padding: const EdgeInsets.all(8),
            child: FittedBox(
              child: Text(
                '$percent%',
                style: AppText.small.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
