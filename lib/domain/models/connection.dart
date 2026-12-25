/// What a point of the graph on Today is. Every kind has its own colour,
/// from those the rest of the app uses.
enum LifeKind {
  habit('Habits', 0xFF6CC5A6),
  goal('Goals', 0xFF8ACBFF),
  project('Projects', 0xFFDDB273),
  exam('Exams', 0xFFE5838C),
  plan('Plans', 0xFFE8EFF5),
  job('Jobs', 0xFFC3A6F0),
  uni('Unis', 0xFFF0A6C8),
  money('Money', 0xFFF1CF9C),
  person('People', 0xFFFFB9BE),
  content('Content', 0xFF7FD6D9),
  whatIf('What if', 0xFF9BB4F5);

  const LifeKind(this.label, this.color);

  final String label;
  final int color;
}

/// One point of the graph: a single goal, plan, expense... by its own name.
class LifeNode {
  const LifeNode({required this.kind, required this.key, required this.label});

  final LifeKind kind;

  /// The id of the item among those of its kind.
  final String key;
  final String label;

  /// Such as `goal:12`.
  String get id => '${kind.name}:$key';
}

/// Two connected nodes, by their ids. The arrow points at [to].
class LifeLink {
  const LifeLink(this.from, this.to);

  final String from;
  final String to;

  bool touches(String id) => from == id || to == id;
}

/// Everything on the graph.
class LifeGraph {
  const LifeGraph(this.nodes, this.links);

  final List<LifeNode> nodes;
  final List<LifeLink> links;

  /// True when there is nothing but the habits, projects and exams that are
  /// always there.
  bool get isJustStarted => nodes.every(
    (node) => const {
      LifeKind.habit,
      LifeKind.project,
      LifeKind.exam,
    }.contains(node.kind),
  );

  int linkCount(LifeNode node) =>
      links.where((link) => link.touches(node.id)).length;

  /// Everything linked to [node].
  List<LifeNode> linkedTo(LifeNode node) {
    final ids = {
      for (final link in links)
        if (link.touches(node.id)) link.from == node.id ? link.to : link.from,
    };
    return [
      for (final other in nodes)
        if (ids.contains(other.id)) other,
    ];
  }
}
