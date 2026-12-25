/// A level is reached once the total XP is at least [minXp].
class Level {
  const Level({
    required this.number,
    required this.minXp,
    required this.badge,
    required this.emoji,
  });

  final int number;
  final int minXp;
  final String badge;
  final String emoji;
}
