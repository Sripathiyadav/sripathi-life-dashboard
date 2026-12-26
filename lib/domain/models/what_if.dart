/// A question parked on Today. Questions can have questions below them, so
/// together they form a tree.
class WhatIf {
  const WhatIf({
    required this.id,
    required this.text,
    this.parentId,
    this.settled = false,
  });

  final int id;

  /// The question this one grew out of, or null at the top.
  final int? parentId;
  final String text;

  /// Answered, or no longer worth a thought.
  final bool settled;

  WhatIf copyWith({String? text, bool? settled}) => WhatIf(
    id: id,
    parentId: parentId,
    text: text ?? this.text,
    settled: settled ?? this.settled,
  );
}
