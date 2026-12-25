import 'dart:math';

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
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// One block per thing to do. The first [filled] blocks light up.
class SegmentBar extends StatelessWidget {
  const SegmentBar({
    super.key,
    required this.filled,
    required this.total,
    required this.color,
  });

  final int filled;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 4,
    children: [
      for (var i = 0; i < total; i++)
        Expanded(
          child: AnimatedContainer(
            duration: _animation,
            height: 14,
            decoration: BoxDecoration(
              color: i < filled ? color : AppColors.raised,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
    ],
  );
}

/// A half circle with tick marks, filled to [percent] (0 to 100).
class ArcGauge extends StatelessWidget {
  const ArcGauge({super.key, required this.percent, required this.caption});

  final int percent;
  final String caption;

  static const _width = 132.0;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(end: percent.clamp(0, 100) / 100),
    duration: _animation,
    builder: (context, value, child) => CustomPaint(
      painter: _ArcPainter(value),
      size: const Size(_width, _width * 0.6),
      child: child,
    ),
    child: SizedBox(
      width: _width,
      height: _width * 0.6,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(30, 30, 30, 0),
        child: FittedBox(
          alignment: Alignment.bottomCenter,
          child: Column(
            children: [
              Text(
                '$percent%',
                style: AppText.number.copyWith(fontSize: 24, height: 1.1),
              ),
              Text(caption, style: AppText.small),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter(this.value);

  /// 0 to 1.
  final double value;

  static const _stroke = 9.0;
  static const _ticks = 41;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final center = Offset(radius, size.height - _stroke / 2);
    final tick = Paint()
      ..color = AppColors.textFaint.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (var i = 0; i < _ticks; i++) {
      final way = Offset.fromDirection(pi + pi * i / (_ticks - 1));
      canvas.drawLine(
        center + way * (radius - 5),
        center + way * (radius - 1),
        tick,
      );
    }
    final box = Rect.fromCircle(center: center, radius: radius - 14);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..color = AppColors.track;
    canvas.drawArc(box, pi, pi, false, arc);
    if (value == 0) return;
    canvas.drawArc(box, pi, pi * value, false, arc..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.value != value;
}
