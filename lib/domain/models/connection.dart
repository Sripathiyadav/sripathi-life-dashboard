/// The parts of the app that the globe on Today connects.
enum LifeArea {
  habits('Habits', 0xFF9BE0C8, '/habits'),
  goals('Goals', 0xFF8ACBFF, '/goals'),
  projects('Projects', 0xFF7FD6D9, '/projects'),
  exams('Exams', 0xFFE5838C, '/exams'),
  plans('Calendar', 0xFFB9DFFF, '/calendar'),
  money('Money', 0xFFDDB273, '/money'),
  jobs('Jobs', 0xFFC3A6F0, '/jobs'),
  uni('Uni', 0xFF9BB4F5, '/uni');

  const LifeArea(this.label, this.color, this.path);

  final String label;
  final int color;

  /// The address of its page.
  final String path;
}

/// One point on the globe: an area itself, or one thing in it.
class LifeNode {
  const LifeNode({
    required this.id,
    required this.label,
    required this.area,
    this.isArea = false,
  });

  /// Such as `goal:12`. An area has the name of its [LifeArea].
  final String id;
  final String label;
  final LifeArea area;
  final bool isArea;
}

/// Two connected nodes, by their ids.
class LifeLink {
  const LifeLink(this.from, this.to, {this.isMember = false});

  final String from;
  final String to;

  /// Only says that a thing belongs to its area.
  final bool isMember;

  bool touches(String id) => from == id || to == id;
}

/// Everything on the globe.
class LifeGraph {
  const LifeGraph(this.nodes, this.links);

  final List<LifeNode> nodes;
  final List<LifeLink> links;

  /// The connections between two things, without the memberships.
  int get connectionCount => links.where((link) => !link.isMember).length;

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
