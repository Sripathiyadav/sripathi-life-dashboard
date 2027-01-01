import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/connection.dart';

/// Draws the graph: a dot for every item, a burgundy one for the centre, thin
/// lines between linked ones, and as many names as fit.
class GraphPainter extends CustomPainter {
  GraphPainter({
    required this.graph,
    required this.places,
    required this.names,
    required this.selected,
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

  /// For screen readers, which open a node by its name. Null when nodes can't
  /// be opened.
  final ValueChanged<LifeNode>? onOpen;

  /// Another look has to be drawn again.
  final _palette = AppColors.palette;

  static const _radius = 3.0;

  /// Whether others hang on it.
  bool _isHub(LifeNode node) => graph.linkCount(node) > 1;

  double _radiusOf(LifeNode node) => node.kind == LifeKind.center
      ? names[node.id]!.width / 2 +
            6 // its name is inside
      : _radius + (_isHub(node) ? 2 : 0);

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

    final nodes = {for (final node in graph.nodes) node.id: node};
    for (final link in graph.links) {
      final isLit = selected != null && link.touches(selected.id);
      _paintLine(
        canvas,
        spots[link.from]!,
        spots[link.to]!,
        _radiusOf(nodes[link.to]!),
        Paint()
          ..strokeWidth = isLit ? 1.6 : 1
          ..color = isLit
              ? AppColors.accent
              : AppColors.edge.withValues(alpha: selected == null ? 1 : 0.4),
      );
    }

    bool isDim(LifeNode node) => selected != null && !near.contains(node.id);

    // The most important names first. One that finds no free place is left
    // out until its node is selected.
    int rank(LifeNode node) => node.id == selected?.id
        ? 1000
        : (near.contains(node.id) ? 500 : 0) + graph.linkCount(node);
    final byRank = [...graph.nodes]..sort((a, b) => rank(b) - rank(a));
    final used = [
      for (final node in graph.nodes)
        Rect.fromCircle(center: spots[node.id]!, radius: _radiusOf(node)),
    ];
    final placed = <(TextPainter, Offset)>[];
    for (final node in byRank) {
      final text = names[node.id]!;
      if (node.kind == LifeKind.center) {
        placed.add((text, spots[node.id]! - text.size.center(Offset.zero)));
        continue;
      }
      if (isDim(node)) continue;
      final boxes = _boxes(
        spots[node.id]!,
        text.size,
        size,
        gap: _radiusOf(node) + 3,
      );
      final box =
          boxes.where((box) => !used.any(box.overlaps)).firstOrNull ??
          (node.id == selected?.id ? _freest(boxes, used) : null);
      if (box == null) continue;
      used.add(box);
      // Lines stop short of a name.
      canvas.drawRect(
        box,
        Paint()..color = AppColors.card.withValues(alpha: 0.8),
      );
      placed.add((text, box.topLeft));
    }

    for (final node in graph.nodes) {
      final at = spots[node.id]!;
      final radius = _radiusOf(node);
      if (node.id == selected?.id) {
        canvas.drawCircle(
          at,
          radius + 5,
          Paint()..color = AppColors.accent.withValues(alpha: 0.35),
        );
      }
      canvas.drawCircle(
        at,
        radius,
        Paint()
          ..color = node.kind == LifeKind.center
              ? AppColors.accentFill
              : isDim(node)
              ? AppColors.edge
              : _isHub(node)
              ? AppColors.text
              : AppColors.tickBox,
      );
    }

    for (final (text, at) in placed) {
      text.paint(canvas, at);
    }
  }

  /// The places for a name: above, below or next to its node.
  static List<Rect> _boxes(
    Offset at,
    Size text,
    Size size, {
    required double gap,
  }) {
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

  /// The one of [boxes] that covers the least of what is [used].
  static Rect _freest(List<Rect> boxes, List<Rect> used) {
    double covered(Rect box) => used
        .where(box.overlaps)
        .map(box.intersect)
        .fold(0, (sum, part) => sum + part.width * part.height);
    return boxes.reduce((a, b) => covered(b) < covered(a) ? b : a);
  }

  static void _paintLine(
    Canvas canvas,
    Offset from,
    Offset to,
    double toRadius,
    Paint paint,
  ) {
    final way = to - from;
    if (way.distance < _radius + toRadius) return;
    canvas.drawLine(from, to - way / way.distance * toRadius, paint);
  }

  @override
  bool shouldRepaint(GraphPainter old) =>
      old.selected?.id != selected?.id ||
      old.graph != graph ||
      old._palette != _palette ||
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

/// The centre has its name in white on its burgundy dot.
TextStyle graphNameStyle(LifeNode node, double size) => AppText.small.copyWith(
  fontSize: size,
  height: 1.15,
  color: node.kind == LifeKind.center ? AppColors.onAccent : AppColors.text,
  fontWeight: node.kind == LifeKind.center ? FontWeight.w600 : null,
);
