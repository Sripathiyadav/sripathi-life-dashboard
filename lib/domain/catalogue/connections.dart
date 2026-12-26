/// The name of the point in the centre of the graph on Today.
const centerName = '2027';

/// What a habit works towards, by the ids of the habit, the exam and the
/// project. The graph on Today draws these links. All its other links come
/// from what you enter, see `connection_rules.dart`.
const examOfHabit = {'itsm': 's1'};
const projectOfHabit = {'german': 'german', 'content': 'content'};

/// The projects that all job applications and all content belong to.
const jobsProjectId = 'werkstudent';
const contentProjectId = 'content';

/// Words that start many names, so they do not tell which one is meant.
const commonNameWords = {
  'university',
  'universität',
  'hochschule',
  'technische',
  'technical',
  'fachhochschule',
};
