import '../models/goal.dart';

/// Ready-made goals. One with a `habitId` counts itself when you tick that
/// habit on Today.
const goalIdeas = [
  GoalIdea(title: 'Pass ITSM', target: 1, unit: 'exam'),
  GoalIdea(title: 'Reach German B1', target: 1, unit: 'certificate'),
  GoalIdea(
    title: 'Study German on 300 days',
    target: 300,
    unit: 'days',
    habitId: 'german',
  ),
  GoalIdea(title: 'Land a Werkstudent job', target: 1, unit: 'job'),
  GoalIdea(
    title: 'Work out 100 times',
    target: 100,
    unit: 'workouts',
    habitId: 'gym',
  ),
];
