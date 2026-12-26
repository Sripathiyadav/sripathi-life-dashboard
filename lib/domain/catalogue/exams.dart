import '../models/exam.dart';

/// All exam subjects. Hours, dates and notes are edited in the app; the values
/// here are only the starting point.
const examSubjects = [
  Exam(
    id: 's1',
    name: 'ITSM',
    date: '2027-02-16',
    notes: 'IT Service Management — past papers priority',
  ),
  Exam(
    id: 's2',
    name: 'DS',
    notes: 'Data Structures — practice problems daily',
    done: true,
  ),
  Exam(id: 's3', name: 'ES', notes: 'Embedded Systems — theory + lab work'),
];

/// Exam dates saved before this day belong to the July 2026 season and are
/// ignored.
const examSeasonStart = '2026-10-01';
