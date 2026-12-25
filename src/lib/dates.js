const DAY_MS = 86400000;

/** YYYY-MM-DD in the device's own time zone (toISOString would give the UTC day). */
export const dateKey = (d = new Date()) =>
  `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;

/** Whole calendar days from one YYYY-MM-DD key to another. */
export const daysBetween = (from, to) => Math.round((Date.parse(to) - Date.parse(from)) / DAY_MS);

export const addDays = (key, n) => new Date(Date.parse(key) + n * DAY_MS).toISOString().slice(0, 10);

/** Monday of the week that contains the given day. */
export const weekKeyOf = (key = dateKey()) => addDays(key, -((new Date(key).getUTCDay() + 6) % 7));

export const greeting = (hour = new Date().getHours()) => {
  if (hour >= 5 && hour < 12) return "Good morning";
  if (hour >= 12 && hour < 18) return "Good afternoon";
  return "Good evening";
};

/** 5 -> "5d left", 0 -> "due today", -116 -> "116d overdue". */
export const deadlineLabel = (days) =>
  days < 0 ? `${-days}d overdue` : days === 0 ? "due today" : `${days}d left`;
