import '../models/project.dart';

/// All projects. Name, progress, status and deadline are edited in the app; the
/// values here are only the starting point.
const projectInfos = [
  ProjectInfo(
    id: 'sprichst',
    label: 'Sprichst',
    weeklyTarget: '1 feature completed and tested',
    note: 'One feature at a time. A small thing that works beats a big plan.',
  ),
  ProjectInfo(
    id: 'werkstudent',
    label: 'Job Plan A/B',
    percent: 15,
    weeklyTarget: '3 applications (A: Werkstudent, B: full-time)',
    note:
        'Jupiter rewards asking. Three applications a week keeps the door '
        'open.',
  ),
  ProjectInfo(
    id: 'content',
    label: 'Content posting',
    weeklyTarget: '2 IG posts + 1 YT Short',
    note:
        'Mercury rewards visible communication. Small and regular beats '
        'perfect.',
  ),
  ProjectInfo(
    id: 'german',
    label: 'German A2/B2',
    deadline: '2027-01-31',
    percent: 10,
    weeklyTarget: '15 min reading/writing every single day',
    note: 'Venus in Gemini = natural language talent. B2 opens far more jobs.',
  ),

  // No longer on the board. They stay here, so that what you wrote about them
  // can still be read.
  ProjectInfo(
    id: 'automator',
    label: 'Job Application Automator',
    percent: 15,
    weeklyTarget: '',
    note: '',
    isRetired: true,
  ),
  ProjectInfo(
    id: 'exams',
    label: 'Masters Exams (Feb 2027)',
    percent: 5,
    weeklyTarget: '',
    note: '',
    isRetired: true,
  ),
];
