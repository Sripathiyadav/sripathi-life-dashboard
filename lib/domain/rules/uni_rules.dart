import '../models/uni_application.dart';

/// What the calendar and the graph call [uni]: the university, or the program
/// too when you apply for more than one there.
String uniTitle(UniApplication uni, List<UniApplication> all) {
  final isOnlyOne = all.every(
    (other) => other.id == uni.id || other.university != uni.university,
  );
  if (isOnlyOne || uni.program.isEmpty) return uni.university;
  // "Data Science (M.Sc.)" is too long for a calendar day.
  final program = uni.program.split(' (').first;
  return '$program, ${uni.university}';
}
