import '../models/project.dart';

/// All projects. Progress, status and deadline are edited in the app; the
/// values here are only the starting point.
const projectInfos = [
  ProjectInfo(
    id: 'werkstudent',
    label: 'Werkstudent Job Search',
    icon: '💼',
    color: 0xFF7F77DD,
    deadline: '2026-08-31',
    percent: 15,
    weeklyTarget: '3 applications + 1 LinkedIn post',
    note:
        'Jupiter rewards asking. Three applications a week keeps the door '
        'open.',
  ),
  ProjectInfo(
    id: 'automator',
    label: 'Job Application Automator',
    icon: '🤖',
    color: 0xFFE24B4A,
    deadline: '2026-07-31',
    percent: 15,
    weeklyTarget: '1 feature completed and tested',
    note:
        'This IS the Saturn antidote. Building visibility tools = fighting '
        'delayed recognition.',
  ),
  ProjectInfo(
    id: examsProjectId,
    label: 'Masters Exams (Feb 2027)',
    icon: '🎓',
    color: 0xFFBA7517,
    deadline: '2027-02-16',
    percent: 5,
    weeklyTarget: '6 study hours + 1 past paper',
    note: 'Must start NOW. Saturn rewards early prep, not last-minute panic.',
  ),
  ProjectInfo(
    id: 'content',
    label: 'Content Creation (IG + YT)',
    icon: '📱',
    color: 0xFF1D9E75,
    weeklyTarget: '2 IG posts + 1 YT Short',
    note:
        'Mercury rewards visible communication. Small and regular beats '
        'perfect.',
  ),
  ProjectInfo(
    id: 'german',
    label: 'German Language (A2 → B1)',
    icon: '🇩🇪',
    color: 0xFF639922,
    deadline: '2027-01-31',
    percent: 10,
    weeklyTarget: '20 min/day every single day',
    note:
        'Venus in Gemini = natural language talent. B1 = 3x job '
        'opportunities.',
  ),
];

/// The calendar shows the exams themselves instead of this project's deadline.
const examsProjectId = 'exams';
