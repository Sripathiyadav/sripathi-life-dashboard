import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/connection.dart';
import 'globe_layout.dart';

/// Draws the globe: a glass ball, the connections as arcs on it, and the nodes
/// with their names. What is behind is fainter.
class GlobePainter extends CustomPainter {
  GlobePainter({
    required this.graph,
    required this.places,
    required this.names,
    required this.turn,
    required this.selected,
  });

  final LifeGraph graph;
  final Map<String, Point3> places;

  /// The measured name of every node, by its id.
  final Map<String, TextPainter> names;
  final double turn;

  /// The tapped node, or null.
  final LifeNode? selected;

  static const _tilt = 0.32;

  /// Room for the names around the ball.
  static double radiusFor(Size size) =>
      math.max(10, math.min(size.width / 2 - 26, size.height / 2 - 12));

  /// Where a node is on the canvas. A z above 0 is in front.
  static (Offset, double) project(Point3 place, double turn, Size size) {
    final p = place.rotated(turn, _tilt);
    return (
      size.center(Offset.zero) + Offset(p.x, -p.y) * radiusFor(size),
      p.z,
    );
  }

  /// 0.15 at the back to 1 at the front.
  static double _clarity(double z) => 0.15 + 0.85 * ((z + 1) / 2);

  @override
  void paint(Canvas canvas, Size size) {
    _paintBall(canvas, size);

    final near = {
      if (selected case final node?) ...[
        node.id,
        for (final other in graph.linkedTo(node)) other.id,
      ],
    };
    for (final link in graph.links) {
      final isLit = selected != null && link.touches(selected!.id);
      _paintLink(canvas, size, link, isLit);
    }

    // From the back to the front.
    final spots = [
      for (final node in graph.nodes)
        (node, project(places[node.id]!, turn, size)),
    ]..sort((a, b) => a.$2.$2.compareTo(b.$2.$2));
    for (final (node, (at, z)) in spots) {
      final dim = selected != null && !near.contains(node.id) ? 0.35 : 1.0;
      final color = Color(node.area.color);
      final radius = (node.isArea ? 6.5 : 3.6) * (0.75 + 0.25 * z);
      if (node.id == selected?.id) {
        canvas.drawCircle(
          at,
          radius + 5,
          Paint()..color = color.withValues(alpha: 0.35),
        );
      }
      canvas.drawCircle(
        at,
        radius,
        Paint()..color = color.withValues(alpha: _clarity(z) * dim),
      );
    }

    // Names on top, the front ones first; a name that would cover another one
    // is left out.
    final used = <Rect>[];
    int rank(LifeNode node) => node.id == selected?.id
        ? 0
        : near.contains(node.id)
        ? 1
        : 2;
    final named =
        [
          for (final spot in spots.reversed)
            if (near.contains(spot.$1.id) ||
                (spot.$1.isArea && spot.$2.$2 > -0.1))
              spot,
        ]..sort((a, b) {
          final byRank = rank(a.$1).compareTo(rank(b.$1));
          return byRank != 0 ? byRank : b.$2.$2.compareTo(a.$2.$2);
        });
    for (final (node, (at, z)) in named) {
      if (z < -0.1 && node.id != selected?.id) continue;
      final text = names[node.id]!;
      final double left = (at.dx - text.width / 2).clamp(
        0.0,
        math.max(0.0, size.width - text.width),
      );
      final double top = (at.dy + 8).clamp(0.0, size.height - text.height);
      final box = Rect.fromLTWH(left, top, text.width, text.height);
      if (used.any(box.overlaps)) continue;
      used.add(box);
      canvas.drawRRect(
        RRect.fromRectAndRadius(box.inflate(2), const Radius.circular(5)),
        Paint()..color = AppColors.background.withValues(alpha: 0.6),
      );
      text.paint(canvas, box.topLeft);
    }
  }

  void _paintBall(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = radiusFor(size);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.5),
          colors: [
            AppColors.accent.withValues(alpha: 0.24),
            AppColors.accent.withValues(alpha: 0.04),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColors.accent.withValues(alpha: 0.13);
    canvas.drawCircle(center, radius, line);
    // Circles around the axis and from pole to pole turn along.
    for (final y in const [-0.5, 0.0, 0.5]) {
      final r = math.sqrt(1 - y * y);
      _paintLoop(canvas, size, line, (a) {
        return Point3(r * math.cos(a), y, r * math.sin(a));
      });
    }
    for (var i = 0; i < 4; i++) {
      final angle = i * math.pi / 4;
      _paintLoop(canvas, size, line, (a) {
        final r = math.cos(a);
        return Point3(r * math.cos(angle), math.sin(a), r * math.sin(angle));
      });
    }
  }

  void _paintLoop(
    Canvas canvas,
    Size size,
    Paint paint,
    Point3 Function(double angle) at,
  ) {
    const steps = 40;
    canvas.drawPath(
      Path()..addPolygon([
        for (var i = 0; i < steps; i++)
          project(at(2 * math.pi * i / steps), turn, size).$1,
      ], true),
      paint,
    );
  }

  void _paintLink(Canvas canvas, Size size, LifeLink link, bool isLit) {
    final from = places[link.from]!;
    final to = places[link.to]!;
    final color = Color(
      graph.nodes.firstWhere((node) => node.id == link.from).area.color,
    );
    const steps = 12;
    var (last, _) = project(from, turn, size);
    for (var i = 1; i <= steps; i++) {
      final t = i / steps;
      final (next, z) = project(
        (from * (1 - t) + to * t).onSurface,
        turn,
        size,
      );
      final strength = isLit
          ? 1.0
          : selected != null
          ? 0.12
          : link.isMember
          ? 0.3
          : 0.8;
      canvas.drawLine(
        last,
        next,
        Paint()
          ..strokeWidth = isLit
              ? 2.2
              : link.isMember
              ? 0.8
              : 1.5
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: strength * _clarity(z)),
      );
      last = next;
    }
  }

  @override
  bool shouldRepaint(GlobePainter old) =>
      old.turn != turn || old.selected != selected || old.graph != graph;
}
