import 'dart:math' as math;
import 'dart:ui';

import '../../domain/models/connection.dart';

const _rounds = 300;

/// 1 leaves the nodes where the springs put them. Lower moves the inner ones out.
const _spread = 0.6;

/// Where every node sits, from (0, 0) at the top left to (1, 1).
///
/// Works like springs: linked nodes pull each other close, all others push
/// each other away, so that what belongs together ends up in one place. The
/// first node keeps the middle. The
/// same graph always looks the same.
Map<String, Offset> graphPositions(LifeGraph graph) {
  final count = graph.nodes.length;
  if (count == 0) return const {};
  final index = {for (final (i, node) in graph.nodes.indexed) node.id: i};
  final links = [
    for (final link in graph.links) (index[link.from]!, index[link.to]!),
  ];

  // Start on a spiral. Nodes of one kind stand next to each other in the list.
  final at = [
    for (var i = 0; i < count; i++)
      Offset.fromDirection(
        i * math.pi * (3 - math.sqrt(5)),
        math.sqrt(i / count) / 2,
      ),
  ];
  final gap = 1 / math.sqrt(count); // the distance that feels right
  for (var round = 0; round < _rounds; round++) {
    final moves = [for (final place in at) -place * 0.9]; // to the middle
    for (var a = 0; a < count; a++) {
      for (var b = a + 1; b < count; b++) {
        final away = at[a] - at[b];
        final push = away * (gap * gap / math.max(away.distanceSquared, 1e-6));
        moves[a] += push;
        moves[b] -= push;
      }
    }
    for (final (a, b) in links) {
      final toB = at[b] - at[a];
      final pull = toB * (toB.distance / gap);
      moves[a] += pull;
      moves[b] -= pull;
    }
    final longest = 0.1 * (1 - round / _rounds); // calms down
    for (var i = 1; i < count; i++) {
      final length = moves[i].distance;
      if (length == 0) continue;
      at[i] += moves[i] * (math.min(length, longest) / length);
    }
  }

  // Use all the room around the middle, up to 1 on every side.
  double farthest(Iterable<double> all) =>
      math.max(1e-6, all.map((v) => v.abs()).reduce(math.max));
  final width = farthest(at.map((place) => place.dx));
  final height = farthest(at.map((place) => place.dy));
  Offset spread(Offset place) {
    final part = Offset(place.dx / width, place.dy / height);
    final way = math.max(part.dx.abs(), part.dy.abs());
    if (way < 1e-6) return const Offset(0.5, 0.5);
    // Most nodes are close to the middle, so those move outwards the most.
    final wider = part * (math.pow(way, _spread) / way);
    return const Offset(0.5, 0.5) + wider / 2;
  }

  return {for (final (i, node) in graph.nodes.indexed) node.id: spread(at[i])};
}
