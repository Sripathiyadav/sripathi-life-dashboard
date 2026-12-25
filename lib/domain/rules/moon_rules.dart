/// The daily line, from the Moon's real position (sidereal, Lahiri).
/// For motivation only.
library;

import 'dart:math' as math;

import '../models/habit.dart';

double _radians(double degrees) => degrees * math.pi / 180;

double _daysSinceJ2000(DateTime date) =>
    (date.millisecondsSinceEpoch -
        DateTime.utc(2000, 1, 1, 12).millisecondsSinceEpoch) /
    Duration.millisecondsPerDay;

/// The Moon's tropical longitude in degrees. Uses the main terms only, which
/// is good to a few tenths of a degree.
double moonLongitude(DateTime date) {
  final d = _daysSinceJ2000(date);
  final mean = 218.316 + 13.176396 * d;
  final elongation = _radians(297.85 + 12.190749 * d);
  final sun = _radians(357.529 + 0.98560028 * d);
  final moon = _radians(134.963 + 13.064993 * d);
  final latitude = _radians(93.272 + 13.22935 * d);
  return (mean +
          6.289 * math.sin(moon) +
          1.274 * math.sin(2 * elongation - moon) +
          0.658 * math.sin(2 * elongation) +
          0.214 * math.sin(2 * moon) -
          0.185 * math.sin(sun) -
          0.114 * math.sin(2 * latitude) +
          0.059 * math.sin(2 * elongation - 2 * moon) +
          0.057 * math.sin(2 * elongation - sun - moon) +
          0.053 * math.sin(2 * elongation + moon) +
          0.046 * math.sin(2 * elongation - sun) -
          0.041 * math.sin(sun - moon)) %
      360;
}

/// The traditional nature of a nakshatra: the tone of the day, and the habits
/// that suit it, best first.
enum MoonTone {
  fixed('Slow, steady day.', ['german', 'study1', 'micro']),
  swift('Quick day, good for short wins.', [
    'micro',
    'apply',
    'movement',
    'german',
  ]),
  gentle('Easy, friendly day.', ['linkedin', 'content', 'journal', 'german']),
  moving('Restless day, so keep moving.', ['gym', 'movement', 'german']),
  fierce('High-energy day.', ['project', 'study1', 'micro', 'german']),
  sharp('Focused day, good for hard things.', [
    'study1',
    'study2',
    'micro',
    'german',
  ]),
  mixed('Mixed day, so keep the list short.', ['german', 'water', 'journal']);

  const MoonTone(this.text, this.habitIds);

  final String text;
  final List<String> habitIds;
}

const _nakshatras = [
  ('Ashwini', MoonTone.swift),
  ('Bharani', MoonTone.fierce),
  ('Krittika', MoonTone.mixed),
  ('Rohini', MoonTone.fixed),
  ('Mrigashira', MoonTone.gentle),
  ('Ardra', MoonTone.sharp),
  ('Punarvasu', MoonTone.moving),
  ('Pushya', MoonTone.swift),
  ('Ashlesha', MoonTone.sharp),
  ('Magha', MoonTone.fierce),
  ('Purva Phalguni', MoonTone.fierce),
  ('Uttara Phalguni', MoonTone.fixed),
  ('Hasta', MoonTone.swift),
  ('Chitra', MoonTone.gentle),
  ('Swati', MoonTone.moving),
  ('Vishakha', MoonTone.mixed),
  ('Anuradha', MoonTone.gentle),
  ('Jyeshtha', MoonTone.sharp),
  ('Mula', MoonTone.sharp),
  ('Purva Ashadha', MoonTone.fierce),
  ('Uttara Ashadha', MoonTone.fixed),
  ('Shravana', MoonTone.moving),
  ('Dhanishta', MoonTone.moving),
  ('Shatabhisha', MoonTone.moving),
  ('Purva Bhadrapada', MoonTone.fierce),
  ('Uttara Bhadrapada', MoonTone.fixed),
  ('Revati', MoonTone.gentle),
];

/// The nakshatra the Moon is in, and its tone.
(String, MoonTone) nakshatraOf(DateTime date) {
  // The distance between the tropical and the sidereal zodiac.
  final ayanamsa = 23.853 + _daysSinceJ2000(date) / 365.25 * 0.01397;
  final sidereal = (moonLongitude(date) - ayanamsa) % 360;
  return _nakshatras[sidereal ~/ (360 / _nakshatras.length)];
}

/// One line for the day. It points at a habit in [habits] that is still open.
String dailyLine(DateTime date, List<Habit> habits, Set<String> done) {
  // Always the Moon at noon, so the line stays the same all day.
  final (name, tone) = nakshatraOf(
    DateTime(date.year, date.month, date.day, 12),
  );
  final open = [
    for (final h in habits)
      if (!done.contains(h.id)) h,
  ];
  if (open.isEmpty) {
    return 'Moon in $name. ${tone.text} Your list is done, so rest.';
  }
  final suited = [
    for (final id in tone.habitIds) ...open.where((h) => h.id == id),
  ];
  final pick = suited.isEmpty ? open.first : suited.first;
  return 'Moon in $name. ${tone.text} Do this first: ${pick.label}.';
}
