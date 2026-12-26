/// What a point of the graph on Today is.
enum LifeKind {
  /// The one point in the centre that everything leads to.
  center('Everything'),
  habit('Habit'),
  goal('Goal'),
  project('Project'),
  exam('Exam'),
  plan('Plan'),
  job('Job'),
  uni('Uni'),
  money('Money'),
  person('Person'),
  content('Content'),
  whatIf('What if');

  const LifeKind(this.label);

  final String label;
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

/// Two connected nodes, by their ids. [from] belongs to [to], so following the
/// links always ends in the centre.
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

  /// True when there is nothing but the projects and exams that are always
  /// there.
  bool get isJustStarted => nodes.every(
    (node) => const {
      LifeKind.center,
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
