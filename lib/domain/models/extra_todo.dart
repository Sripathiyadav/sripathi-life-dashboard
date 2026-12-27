/// A to-do that belongs to one day only, such as the salon or going out.
class ExtraTodo {
  const ExtraTodo({required this.id, required this.text, this.done = false});

  final int id;
  final String text;
  final bool done;
}
