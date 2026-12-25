import { addDays, dateKey, weekKeyOf } from "./dates.js";

export const WEEKDAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

/** Monday = 0 ... Sunday = 6. */
export const weekdayOf = (key) => (new Date(key).getUTCDay() + 6) % 7;

export const weekDays = (key = dateKey()) =>
  WEEKDAYS.map((_, i) => addDays(weekKeyOf(key), i));

/** An event falls on its own date, and from then on every weekday listed in `repeat`. */
export const eventsOn = (events, day) =>
  events
    .filter((e) => e.date === day || (day > e.date && (e.repeat || []).includes(weekdayOf(day))))
    .sort((a, b) => (a.time || "").localeCompare(b.time || ""));
