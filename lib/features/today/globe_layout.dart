import 'dart:math' as math;

import '../../domain/models/connection.dart';

/// A point in space. The globe has its middle at 0 and a radius of 1; `z`
/// points at you.
class Point3 {
  const Point3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  Point3 operator +(Point3 o) => Point3(x + o.x, y + o.y, z + o.z);
  Point3 operator *(double f) => Point3(x * f, y * f, z * f);

  Point3 cross(Point3 o) =>
      Point3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);

  /// The same direction, on the surface of the globe.
  Point3 get onSurface {
    final length = math.sqrt(x * x + y * y + z * z);
    return length == 0 ? const Point3(0, 0, 1) : this * (1 / length);
  }

  /// Turned by [turn] around the axis of the globe, then tilted to you.
  Point3 rotated(double turn, double tilt) {
    final x1 = x * math.cos(turn) + z * math.sin(turn);
    final z1 = z * math.cos(turn) - x * math.sin(turn);
    return Point3(
      x1,
      y * math.cos(tilt) - z1 * math.sin(tilt),
      y * math.sin(tilt) + z1 * math.cos(tilt),
    );
  }
}

/// Where every node sits: the areas evenly spread, and each thing in a ring
/// around its area.
Map<String, Point3> globePositions(LifeGraph graph) {
  const ringSize = 0.36;
  final places = <String, Point3>{};
  final areas = LifeArea.values;
  for (final (i, area) in areas.indexed) {
    // A spiral from pole to pole spreads points evenly.
    final y = 1 - 2 * (i + 0.5) / areas.length;
    final angle = i * math.pi * (3 - math.sqrt(5));
    final r = math.sqrt(1 - y * y);
    final center = Point3(r * math.cos(angle), y, r * math.sin(angle));
    places[area.name] = center;

    final side = const Point3(0, 1, 0).cross(center).onSurface;
    final up = center.cross(side);
    final things = [
      for (final node in graph.nodes)
        if (node.area == area && !node.isArea) node,
    ];
    for (final (k, node) in things.indexed) {
      final around = 2 * math.pi * k / things.length + i;
      places[node.id] =
          (center +
                  side * (ringSize * math.cos(around)) +
                  up * (ringSize * math.sin(around)))
              .onSurface;
    }
  }
  return places;
}
