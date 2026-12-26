import '../models/weekly_review.dart';

/// The numbers of the Sunday review. `countedBy` says which habits fill in the
/// number, and how much one tick adds. The old study blocks are still in it, so
/// the days before the new habit list count too.
const weeklyTargets = [
  WeeklyTarget(
    id: 'german',
    label: 'German (7 days)',
    target: 7,
    countedBy: {'german': 1},
  ),
  WeeklyTarget(
    id: 'study',
    label: 'ITSM study hours',
    target: 5,
    countedBy: {'itsm': 0.75, 'study1': 1.5, 'study2': 1.5, 'study3': 1},
  ),
  WeeklyTarget(
    id: 'apps',
    label: 'Applications sent',
    target: 3,
    countedBy: {'apply': 1},
    countsApplications: true,
  ),
  WeeklyTarget(
    id: 'code',
    label: 'Code questions',
    target: 5,
    countedBy: {'code': 1},
  ),
  WeeklyTarget(
    id: 'gym',
    label: 'Calisthenics sessions',
    target: 3,
    countedBy: {'gym': 1},
  ),
  WeeklyTarget(
    id: 'content',
    label: 'Content pieces published',
    target: 2,
    countedBy: {'content': 1},
  ),
];

const weeklyThemes = [
  '🔴 Movement (Rahu)',
  '🔵 Discipline (Saturn)',
  '🟢 Visibility (Mercury)',
];
