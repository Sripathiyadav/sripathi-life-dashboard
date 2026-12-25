import '../models/day_mode.dart';
import '../models/habit.dart';

const _everyDay = {DayMode.work, DayMode.free, DayMode.exam};

/// All habits. Add, remove or change them here; the XP limits of each day
/// follow by themselves.
const habits = [
  Habit(
    id: 'itsm',
    label: 'ITSM — 45 min',
    icon: '📚',
    xp: 25,
    modes: _everyDay,
    note: 'Active recall and past papers. No highlights.',
  ),
  Habit(
    id: 'german',
    label: 'German reading/writing — 15 min',
    icon: '🇩🇪',
    xp: 15,
    modes: _everyDay,
    note: 'Commute counts. Non-negotiable.',
  ),
  Habit(
    id: 'gym',
    label: 'Calisthenics / core',
    icon: '💪',
    xp: 20,
    modes: {DayMode.free, DayMode.exam},
    note: 'Protect the body. It also clears the head.',
  ),
  Habit(
    id: 'code',
    label: 'Code question',
    icon: '🧩',
    xp: 15,
    modes: {DayMode.work, DayMode.free},
    note: 'One question, solved and understood.',
  ),
  Habit(
    id: 'content',
    label: 'Post content',
    icon: '📱',
    xp: 20,
    modes: {DayMode.free},
    note: 'Take one from the Ideas tab. Done beats perfect.',
  ),
  Habit(
    id: 'protein',
    label: 'Protein',
    icon: '🍗',
    xp: 10,
    modes: _everyDay,
    note: 'Some in every meal.',
  ),
  Habit(
    id: 'water',
    label: 'Water',
    icon: '💧',
    xp: 5,
    modes: _everyDay,
    note: '2 litres. Track with the bottle.',
  ),
  Habit(
    id: 'skin',
    label: 'Skin routine',
    icon: '🧴',
    xp: 5,
    modes: _everyDay,
    note: 'Morning and evening.',
  ),
  Habit(
    id: 'sleep',
    label: 'Sleep 6–7 h',
    icon: '🌙',
    xp: 10,
    modes: _everyDay,
    note: "Saturn armor. Don't skip.",
  ),
];

/// Old habit -> the habit that took its place. Goals that an old habit counted
/// go on with the new one.
const replacedHabits = {
  'study1': 'itsm',
  'study2': 'itsm',
  'study3': 'itsm',
  'movement': 'gym',
};
