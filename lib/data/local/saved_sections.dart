/// Section of `AppDataCodec` -> its name in the browser's storage.
///
/// A new list of items with an `id` only needs a line here to be saved and
/// synced. Anything else also needs its place in `DeviceRecords`.
const savedSections = {
  'totalXP': 'sri_total_xp',
  'streak': 'sri_streak',
  'lastActive': 'sri_last_active',
  'jokerDays': 'sri_joker_days',
  'projects': 'sri_projects',
  'examSubjects': 'sri_exams',
  'contentItems': 'sri_content',
  'weeklyReviews': 'sri_reviews',
  'weekXPLog': 'sri_week_xp',
  'events': 'sri_events',
  'phoneEvents': 'sri_phone_events',
  'workDays': 'sri_work_days',
  'extras': 'sri_extras',
  'dailies': 'sri_dailies',
  'goals': 'sri_goals',
  'skipPasses': 'sri_skip_passes',
  'lastMode': 'sri_last_mode',
  'whatIfs': 'sri_what_ifs',
  'loan': 'sri_loan',
  'rent': 'sri_rent',
  'moneyEntries': 'sri_money',
  'moneyShares': 'sri_money_shares',
  'jobs': 'sri_jobs',
  'unis': 'sri_unis',
  'journal': 'sri_journal',
  'reminder': 'sri_reminder',
  'appearance': 'sri_appearance',
};

/// The mode, ticks and main task of a day are saved under this and the date.
const savedDayPrefix = 'sri_day_';
