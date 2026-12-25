import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/connection.dart';
import '../../shared/widgets/home_widget.dart';
import 'graph_layout.dart';
import 'graph_painter.dart';

/// A graph of everything you entered and how it is connected, with the names
/// that fit. A tap opens it large.
class GraphWidget extends StatelessWidget {
  const GraphWidget({super.key, required this.graph, required this.onTap});

  final LifeGraph graph;

  /// Shows a [LargeGraph].
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => HomeWidget(
    title: 'How it all connects',
    onTap: onTap,
    child: _Graph(graph: graph, fontSize: 11),
  );
}

/// The graph on the whole screen, with all names and what the colours mean.
/// Pinch or scroll to come closer, drag to move, tap a point to open that item.
class LargeGraph extends StatelessWidget {
  const LargeGraph({super.key, required this.graph, required this.onOpen});

  final LifeGraph graph;
  final ValueChanged<LifeNode> onOpen;

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    backgroundColor: AppColors.background,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.card, AppColors.cardEnd],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'How it all connects',
                      style: AppText.title.copyWith(fontSize: 20),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'Close',
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  for (final kind in LifeKind.values)
                    if (graph.nodes.any((node) => node.kind == kind))
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          CircleAvatar(
                            radius: 4.5,
                            backgroundColor: Color(kind.color),
                          ),
                          Text(kind.label, style: AppText.small),
                        ],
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
    ),
  );
}

/// The points and, below them, one line about the selected one.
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
    final font = DefaultTextStyle.of(context).style
        .merge(graphNameStyle.copyWith(fontSize: widget.fontSize));
    _names = {
      for (final node in widget.graph.nodes)
        node.id:
            TextPainter(
              text: TextSpan(text: node.label, style: font),
              maxLines: 1,
              ellipsis: '…',
              textDirection: TextDirection.ltr,
              textScaler: MediaQuery.textScalerOf(context),
            )..layout(
              maxWidth: widget.fontSize * (widget.onOpen == null ? 10 : 20),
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
                  showAllNames: onOpen != null,
                  onOpen: onOpen,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Expanded(
          child: onOpen == null
              ? canvas
              : InteractiveViewer(
                  transformationController: _view,
                  maxScale: 5,
                  child: canvas,
                ),
        ),
        // Always one line, so that the graph keeps its size.
        Text(
          selected == null
              ? _hint(graph, isLarge: onOpen != null)
              : _about(graph, selected),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.small,
        ),
      ],
    );
  }

  static String _hint(LifeGraph graph, {required bool isLarge}) =>
      graph.isJustStarted
      ? 'Add a goal or a plan to see it here'
      : '${graph.links.length} connections · '
            '${isLarge ? 'tap a point to open it' : 'tap to see all names'}';

  static String _about(LifeGraph graph, LifeNode node) {
    final linked = graph.linkedTo(node);
    return linked.isEmpty
        ? '${node.label} · not linked yet'
        : '${node.label} → ${linked.map((other) => other.label).join(', ')}';
  }
}
