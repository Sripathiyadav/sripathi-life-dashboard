import { addDays, daysBetween } from "./dates.js";

export const JOKERS_PER_MONTH = 2;

const usedInMonth = (jokerDays, day) =>
  jokerDays.filter((d) => d.slice(0, 7) === day.slice(0, 7)).length;

export const jokersLeft = (jokerDays, today) =>
  Math.max(0, JOKERS_PER_MONTH - usedInMonth(jokerDays, today));

/**
 * Days missed since lastActive that jokers can cover.
 * Returns [] when nothing was missed, or null when there are too few jokers and the streak breaks.
 */
export function coverMissedDays(lastActive, today, jokerDays) {
  const covered = [];
  const gap = daysBetween(lastActive, today);
  for (let i = 1; i < gap; i++) {
    const day = addDays(lastActive, i);
    if (jokersLeft([...jokerDays, ...covered], day) === 0) return null;
    covered.push(day);
  }
  return covered;
}
