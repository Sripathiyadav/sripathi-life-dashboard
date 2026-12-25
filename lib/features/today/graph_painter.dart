import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/connection.dart';

/// Draws the graph: a dot for every item in the colour of its kind, thin arrows
/// between linked ones, and as many names as fit.
class GraphPainter extends CustomPainter {
  GraphPainter({
    required this.graph,
    required this.places,
    required this.names,
    required this.selected,
    required this.showAllNames,
    this.zoom = 1,
    required this.onOpen,
  });

  final LifeGraph graph;

  /// See `graphPositions`.
  final Map<String, Offset> places;

  /// The measured name of every node, by its id.
  final Map<String, TextPainter> names;

  /// The node under the mouse or tapped last, or null.
  final LifeNode? selected;

  /// How much the canvas is enlarged. Dots and names keep their size, so that
  /// coming closer makes room between them.
  final double zoom;

  /// Also draws the names that find no free place.
  final bool showAllNames;

  /// For screen readers, which open a node by its name. Null when nodes can't
  /// be opened.
  final ValueChanged<LifeNode>? onOpen;

  static const _radius = 4.5;

  /// Where a node is on the canvas, with room for names around it.
  static Offset spotOf(Offset place, Size size) {
    final room = Offset(math.min(34, size.width / 8), 20);
    return Offset(
      room.dx + place.dx * math.max(0, size.width - 2 * room.dx),
      room.dy + place.dy * math.max(0, size.height - 2 * room.dy),
    );
  }

  @override
  void paint(Canvas canvas, Size box) {
    canvas.scale(1 / zoom);
    final size = box * zoom;
    final selected = this.selected;
    final spots = {
      for (final node in graph.nodes)
        node.id: spotOf(places[node.id]!, box) * zoom,
    };
    final near = {
      if (selected != null) ...[
        selected.id,
        for (final other in graph.linkedTo(selected)) other.id,
      ],
    };

    for (final link in graph.links) {
      final isLit = selected != null && link.touches(selected.id);
      _paintArrow(
        canvas,
        spots[link.from]!,
        spots[link.to]!,
        Paint()
          ..strokeWidth = isLit ? 1.8 : 1
          ..color = AppColors.accent.withValues(
            alpha: isLit
                ? 1
                : selected != null
                ? 0.15
                : 0.6,
          ),
      );
    }

    bool isDim(LifeNode node) => selected != null && !near.contains(node.id);
    for (final node in graph.nodes) {
      final at = spots[node.id]!;
      final color = Color(node.kind.color);
      final radius = _radius + math.min(3, graph.linkCount(node) * 0.4);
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
        Paint()..color = color.withValues(alpha: isDim(node) ? 0.3 : 1),
      );
      canvas.drawCircle(
        at,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = AppColors.text.withValues(alpha: isDim(node) ? 0.2 : 0.75),
      );
    }

    // The most important names first. One that finds no free place is left
    // out until its node is selected.
    int rank(LifeNode node) => node.id == selected?.id
        ? 1000
        : (near.contains(node.id) ? 500 : 0) + graph.linkCount(node);
    final byRank = [...graph.nodes]..sort((a, b) => rank(b) - rank(a));
    final used = [
      for (final at in spots.values)
        Rect.fromCircle(center: at, radius: _radius),
    ];
    for (final node in byRank) {
      if (isDim(node)) continue;
      final text = names[node.id]!;
      final boxes = _boxes(spots[node.id]!, text.size, size);
      final box =
          boxes.where((box) => !used.any(box.overlaps)).firstOrNull ??
          (showAllNames || node.id == selected?.id ? boxes.first : null);
      if (box == null) continue;
      used.add(box);
      text.paint(canvas, box.topLeft);
    }
  }

  /// The places for a name: above, below or next to its node.
  static List<Rect> _boxes(Offset at, Size text, Size size) {
    const gap = _radius + 4;
    final left = at.dx - text.width / 2;
    final middle = at.dy - text.height / 2;
    return [
      for (final corner in [
        Offset(left, at.dy - gap - text.height),
        Offset(left, at.dy + gap),
        Offset(at.dx + gap, middle),
        Offset(at.dx - gap - text.width, middle),
      ])
        Offset(
              corner.dx.clamp(0, math.max(0, size.width - text.width)),
              corner.dy.clamp(0, math.max(0, size.height - text.height)),
            ) &
            text,
    ];
  }

  static void _paintArrow(Canvas canvas, Offset from, Offset to, Paint paint) {
    final way = to - from;
    if (way.distance < 2 * _radius) return;
    final step = way / way.distance;
    final tip = to - step * (_radius + 3);
    canvas.drawLine(from, tip, paint);
    final side = Offset(-step.dy, step.dx) * 2.5;
    final back = tip - step * 5;
    canvas.drawPath(
      Path()..addPolygon([tip, back + side, back - side], true),
      paint,
    );
  }

  @override
  bool shouldRepaint(GraphPainter old) =>
      old.selected?.id != selected?.id ||
      old.graph != graph ||
      old.zoom != zoom ||
      old.names != names;

  @override
  SemanticsBuilderCallback? get semanticsBuilder {
    final onOpen = this.onOpen;
    if (onOpen == null) return null;
    return (size) => [
      for (final node in graph.nodes)
        CustomPainterSemantics(
          rect: Rect.fromCircle(
            center: spotOf(places[node.id]!, size),
            radius: 14,
          ),
          properties: SemanticsProperties(
            button: true,
            label: '${node.label}, ${node.kind.label}',
            textDirection: TextDirection.ltr,
            onTap: () => onOpen(node),
          ),
        ),
    ];
  }

  @override
  bool shouldRebuildSemantics(GraphPainter oldDelegate) =>
      oldDelegate.graph != graph;
}

/// The shadow keeps names readable where lines cross them.
final graphNameStyle = AppText.small.copyWith(
  height: 1.15,
  color: AppColors.textSoft,
  shadows: const [
    Shadow(color: AppColors.background, blurRadius: 3),
    Shadow(color: AppColors.background, blurRadius: 3),
  ],
);
