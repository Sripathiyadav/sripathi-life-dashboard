import '../models/weekly_review.dart';

/// The numbers of the Sunday review. `countedBy` says which habits fill in the
/// number, and how much one tick adds.
const weeklyTargets = [
  WeeklyTarget(
    id: 'german',
    label: 'German (7 days)',
    target: 7,
    countedBy: {'german': 1},
  ),
  WeeklyTarget(
    id: 'apps',
    label: 'Applications sent',
    target: 3,
    countedBy: {'apply': 1},
  ),
  WeeklyTarget(
    id: 'project',
    label: 'Side project sessions',
    target: 2,
    countedBy: {'project': 1},
  ),
  WeeklyTarget(
    id: 'gym',
    label: 'Gym sessions',
    target: 3,
    countedBy: {'gym': 1},
  ),
  WeeklyTarget(
    id: 'content',
    label: 'Content pieces published',
    target: 2,
    countedBy: {'content': 1},
  ),
  WeeklyTarget(
    id: 'study',
    label: 'Study hours',
    target: 6,
    countedBy: {'study1': 1.5, 'study2': 1.5, 'study3': 1},
  ),
];

const weeklyThemes = [
  '🔴 Movement (Rahu)',
  '🔵 Discipline (Saturn)',
  '🟢 Visibility (Mercury)',
];
