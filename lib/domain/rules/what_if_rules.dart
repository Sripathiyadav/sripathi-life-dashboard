import '../models/what_if.dart';

/// The questions right below [parentId], or the top ones for null.
List<WhatIf> questionsBelow(List<WhatIf> all, int? parentId) => [
  for (final question in all)
    if (question.parentId == parentId) question,
];

/// Removes [question] and everything that grew out of it.
List<WhatIf> withoutBranch(List<WhatIf> all, WhatIf question) {
  final removed = {question.id};
  // A question is always added after its parent, so one pass finds them all.
  for (final other in all) {
    if (removed.contains(other.parentId)) removed.add(other.id);
  }
  return [
    for (final other in all)
      if (!removed.contains(other.id)) other,
  ];
}
