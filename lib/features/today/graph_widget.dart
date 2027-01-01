import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/connection.dart';
import '../../shared/widgets/app_card.dart';
import 'graph_layout.dart';
import 'graph_painter.dart';

/// A graph of everything you entered and how it is connected, with the names
/// that fit. A tap opens it large.
class GraphCard extends StatelessWidget {
  const GraphCard({super.key, required this.graph, required this.onTap});

  final LifeGraph graph;

  /// Shows a [LargeGraph].
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppSurface(
    child: MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpace.xs,
              children: [
                CardHeading(
                  'Graph',
                  // Without the centre.
                  end: '${graph.nodes.length - 1} items',
                ),
                Expanded(child: _Graph(graph: graph, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The graph on the whole screen. Pinch or scroll to come closer and see more
/// names, drag to move, tap a point to open that item.
class LargeGraph extends StatelessWidget {
  const LargeGraph({super.key, required this.graph, required this.onOpen});

  final LifeGraph graph;
  final ValueChanged<LifeNode> onOpen;

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    backgroundColor: AppColors.card,
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(21, 13, 21, 21),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              children: [
                Expanded(child: Text('Graph', style: AppText.title)),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Close',
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Expanded(
              child: _Graph(graph: graph, onOpen: onOpen, fontSize: 13),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The points and, when large, one line about the selected one below them.
class _Graph extends StatefulWidget {
  const _Graph({required this.graph, required this.fontSize, this.onOpen});

  final LifeGraph graph;
  final double fontSize;

  /// Opens an item. Null in the small widget, where the points are too close
  /// together for that.
  final ValueChanged<LifeNode>? onOpen;

  @override
  State<_Graph> createState() => _GraphState();
}

class _GraphState extends State<_Graph> {
  late Map<String, Offset> _places = graphPositions(widget.graph);
  var _names = <String, TextPainter>{};
  String? _selectedId;

  /// How far the large graph is moved and enlarged.
  final _view = TransformationController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measureNames();
  }

  @override
  void didUpdateWidget(_Graph old) {
    super.didUpdateWidget(old);
    if (_shapeOf(old.graph) != _shapeOf(widget.graph)) {
      _places = graphPositions(widget.graph);
    }
    _measureNames();
  }

  @override
  void dispose() {
    _disposeNames();
    _view.dispose();
    super.dispose();
  }

  /// Everything the places depend on.
  static String _shapeOf(LifeGraph graph) => [
    for (final node in graph.nodes) node.id,
    for (final link in graph.links) '${link.from}>${link.to}',
  ].join(' ');

  void _disposeNames() {
    for (final name in _names.values) {
      name.dispose();
    }
  }

  void _measureNames() {
    _disposeNames();
    final font = DefaultTextStyle.of(context).style;
    _names = {
      for (final node in widget.graph.nodes)
        node.id:
            TextPainter(
              text: TextSpan(
                text: node.label,
                style: font.merge(graphNameStyle(node, widget.fontSize)),
              ),
              maxLines: 1,
              ellipsis: '…',
              textDirection: TextDirection.ltr,
              textScaler: MediaQuery.textScalerOf(context),
            )..layout(
              maxWidth: math.min(
                widget.fontSize * (widget.onOpen == null ? 10 : 20),
                MediaQuery.sizeOf(context).width * 0.4,
              ),
            ),
    };
  }

  /// The node next to [finger], or null.
  LifeNode? _nodeAt(Offset finger, Size size) {
    LifeNode? best;
    var bestDistance = 22 / _view.value.getMaxScaleOnAxis();
    for (final node in widget.graph.nodes) {
      final spot = GraphPainter.spotOf(_places[node.id]!, size);
      final distance = (spot - finger).distance;
      if (distance < bestDistance) {
        best = node;
        bestDistance = distance;
      }
    }
    return best;
  }

  void _select(LifeNode? node) {
    if (node?.id != _selectedId) setState(() => _selectedId = node?.id);
  }

  @override
  Widget build(BuildContext context) {
    final graph = widget.graph;
    final onOpen = widget.onOpen;
    final selected = graph.nodes
        .where((node) => node.id == _selectedId)
        .firstOrNull;
    final canvas = LayoutBuilder(
      builder: (context, box) => MouseRegion(
        cursor: selected == null ? MouseCursor.defer : SystemMouseCursors.click,
        onHover: (mouse) => _select(_nodeAt(mouse.localPosition, box.biggest)),
        onExit: (_) => _select(null),
        child: GestureDetector(
          behavior: onOpen == null ? null : HitTestBehavior.opaque,
          onTapUp: onOpen == null
              ? null
              : (tap) {
                  final node = _nodeAt(tap.localPosition, box.biggest);
                  _select(node);
                  if (node != null) onOpen(node);
                },
          child: RepaintBoundary(
            child: ValueListenableBuilder(
              valueListenable: _view,
              builder: (context, view, _) => CustomPaint(
                size: Size.infinite,
                painter: GraphPainter(
                  zoom: view.getMaxScaleOnAxis(),
                  graph: graph,
                  places: _places,
                  names: _names,
                  selected: selected,
                  onOpen: onOpen,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (onOpen == null) return canvas;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.s,
      children: [
        Expanded(
          child: InteractiveViewer(
            transformationController: _view,
            maxScale: 5,
            child: canvas,
          ),
        ),
        // Always one line, so that the graph keeps its size.
        Text(
          selected == null ? _hint(graph) : _about(graph, selected),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.small,
        ),
      ],
    );
  }

  static String _hint(LifeGraph graph) => graph.isJustStarted
      ? 'Add a goal or a plan to see it here'
      : 'Tap a point to open it, zoom in for more names';

  static String _about(LifeGraph graph, LifeNode node) {
    final linked = graph.linkedTo(node).map((other) => other.label);
    return '${node.kind.label}: ${node.label}, linked to ${linked.join(', ')}';
  }
}
