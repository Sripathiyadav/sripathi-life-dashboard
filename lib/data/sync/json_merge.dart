import 'dart:math' as math;

/// Compares JSON values. 40 and 40.0 are the same.
bool jsonEquals(dynamic a, dynamic b) {
  if (a is Map && b is Map) {
    return a.length == b.length &&
        a.keys.every((k) => b.containsKey(k) && jsonEquals(a[k], b[k]));
  }
  if (a is List && b is List) {
    return a.length == b.length &&
        [for (var i = 0; i < a.length; i++) i]
            .every((i) => jsonEquals(a[i], b[i]));
  }
  return a == b;
}

/// Totals that both devices add to, so both additions count.
final _counters = RegExp(r'^(totalXP|weekXPLog/[^/]+|goals:[^/]+/current)$');

/// Joins two versions of one record that both come from [base]. Null means
/// "not there".
///
/// - Changed on one side only: that change counts.
/// - Changed on both: fields are joined one by one, totals add up, an edit
///   beats a deletion, and otherwise the newer change wins.
dynamic mergeJson({
  required String path,
  required dynamic base,
  required dynamic mine,
  required dynamic theirs,
  required bool mineIsNewer,
}) {
  if (jsonEquals(mine, theirs) || jsonEquals(mine, base)) return theirs;
  if (jsonEquals(theirs, base)) return mine;
  if (mine == null) return theirs;
  if (theirs == null) return mine;
  // Half of one streak and half of another make no sense. The days this device
  // adds are counted again on top, see `continueStreak`.
  if (path == 'streak') return theirs;
  if (_counters.hasMatch(path) && mine is num && theirs is num) {
    return math.max<num>(0, theirs + mine - (base is num ? base : 0));
  }
  if (mine is Map && theirs is Map) {
    final merged = <String, dynamic>{};
    for (final key in {...theirs.keys, ...mine.keys}.cast<String>()) {
      final value = mergeJson(
        path: '$path/$key',
        base: base is Map ? base[key] : null,
        mine: mine[key],
        theirs: theirs[key],
        mineIsNewer: mineIsNewer,
      );
      if (value != null) merged[key] = value;
    }
    return merged;
  }
  return mineIsNewer ? mine : theirs;
}
