import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/connection.dart';
import '../../shared/widgets/home_widget.dart';
import 'globe_layout.dart';
import 'globe_painter.dart';

/// A globe of everything in Sri OS and how it is connected. It turns once by
/// itself; after that you turn it by dragging sideways. Tap a point to see
/// what it is linked to.
class GlobeWidget extends StatefulWidget {
  const GlobeWidget({super.key, required this.graph, required this.onOpen});

  final LifeGraph graph;

  /// Opens the page of an area.
  final ValueChanged<LifeArea> onOpen;

  @override
  State<GlobeWidget> createState() => _GlobeWidgetState();
}

class _GlobeWidgetState extends State<GlobeWidget>
    with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  );
  late Map<String, Point3> _places;
  var _names = <String, TextPainter>{};

  /// How far the globe was dragged.
  var _dragged = 0.0;
  String? _selectedId;

  double get _turn => _dragged + _spin.value * 2 * math.pi;

  LifeNode? get _selected =>
      widget.graph.nodes.where((node) => node.id == _selectedId).firstOrNull;

  @override
  void initState() {
    super.initState();
    _places = globePositions(widget.graph);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measureNames();
    // Some people switch moving things off on their device.
    if (MediaQuery.disableAnimationsOf(context)) {
      _spin.stop();
    } else if (_spin.value == 0) {
      _spin.forward();
    }
  }

  @override
  void didUpdateWidget(GlobeWidget old) {
    super.didUpdateWidget(old);
    _places = globePositions(widget.graph);
    _measureNames();
  }

  @override
  void dispose() {
    _spin.dispose();
    for (final name in _names.values) {
      name.dispose();
    }
    super.dispose();
  }

  void _measureNames() {
    for (final name in _names.values) {
      name.dispose();
    }
    final font = DefaultTextStyle.of(context).style;
    _names = {
      for (final node in widget.graph.nodes)
        node.id: TextPainter(
          text: TextSpan(
            text: node.label,
            style: font.merge(
              AppText.small.copyWith(
                fontSize: node.isArea ? 12 : 11,
                height: 1.2,
                color: node.isArea ? Colors.white : AppColors.textSoft,
                fontWeight: node.isArea ? FontWeight.w600 : null,
              ),
            ),
          ),
          maxLines: 1,
          ellipsis: '…',
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: 130),
    };
  }

  /// Selects the point next to the finger, or nothing.
  void _select(Offset finger, Size size) {
    LifeNode? best;
    var bestDistance = 26.0;
    for (final node in widget.graph.nodes) {
      final (at, z) = GlobePainter.project(_places[node.id]!, _turn, size);
      final distance = (at - finger).distance;
      if (z > -0.3 && distance < bestDistance) {
        best = node;
        bestDistance = distance;
      }
    }
    setState(() => _selectedId = best?.id);
    if (best != null) _spin.stop();
  }

  @override
  Widget build(BuildContext context) {
    final graph = widget.graph;
    final selected = _selected;
    return HomeWidget(
      title: 'How it all connects',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Semantics(
                image: true,
                label:
                    'A globe with ${graph.nodes.length} points and '
                    '${graph.connectionCount} connections between them',
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (tap) => _select(tap.localPosition, box.biggest),
                    onHorizontalDragStart: (_) => _spin.stop(),
                    onHorizontalDragUpdate: (drag) => setState(
                      () => _dragged +=
                          drag.delta.dx / GlobePainter.radiusFor(box.biggest),
                    ),
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _spin,
                        builder: (context, _) => CustomPaint(
                          size: Size.infinite,
                          painter: GlobePainter(
                            graph: graph,
                            places: _places,
                            names: _names,
                            turn: _turn,
                            selected: selected,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (selected == null)
            Text(
              '${graph.connectionCount} connections · tap a point, drag to '
              'turn',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.small,
            )
          else
            _Selected(
              node: selected,
              linked: graph.linkedTo(selected),
              onOpen: () => widget.onOpen(selected.area),
            ),
        ],
      ),
    );
  }
}

/// What the tapped point is, and what it is linked to.
class _Selected extends StatelessWidget {
  const _Selected({
    required this.node,
    required this.linked,
    required this.onOpen,
  });

  final LifeNode node;
  final List<LifeNode> linked;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              node.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.strong.copyWith(color: Color(node.area.color)),
            ),
            Text(
              linked.isEmpty
                  ? 'Nothing here yet'
                  : linked.map((other) => other.label).join(', '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.small,
            ),
          ],
        ),
      ),
      TextButton(onPressed: onOpen, child: const Text('Open')),
    ],
  );
}
