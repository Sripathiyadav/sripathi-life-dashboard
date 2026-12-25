import test from "node:test";
import assert from "node:assert/strict";
import { addDays, daysBetween, deadlineLabel, greeting, weekKeyOf } from "./dates.js";
import { coverMissedDays, jokersLeft } from "./streak.js";
import { eventsOn, weekDays } from "./calendar.js";
import { dailyLine, moonLongitude, nakshatraOf } from "./astro.js";

test("dates", () => {
  assert.equal(daysBetween("2026-12-25", "2027-02-16"), 53);
  assert.equal(addDays("2026-12-31", 1), "2027-01-01");
  assert.equal(weekKeyOf("2026-12-27"), "2026-12-21"); // Sunday belongs to the week before
  assert.equal(weekKeyOf("2026-12-28"), "2026-12-28");
  assert.deepEqual([4, 5, 12, 18].map(greeting), ["Good evening", "Good morning", "Good afternoon", "Good evening"]);
  assert.deepEqual([3, 0, -116].map(deadlineLabel), ["3d left", "due today", "116d overdue"]);
});

test("jokers cover up to two missed days a month", () => {
  assert.deepEqual(coverMissedDays("2027-01-10", "2027-01-11", []), []);
  assert.deepEqual(coverMissedDays("2027-01-10", "2027-01-12", []), ["2027-01-11"]);
  assert.equal(coverMissedDays("2027-01-10", "2027-01-14", []), null);
  assert.equal(coverMissedDays("2027-01-10", "2027-01-12", ["2027-01-03", "2027-01-05"]), null);
  // each missed day uses the jokers of its own month
  assert.equal(coverMissedDays("2027-01-29", "2027-02-03", []).length, 4);
  assert.equal(jokersLeft(["2027-01-03"], "2027-01-20"), 1);
  assert.equal(jokersLeft(["2027-01-03"], "2027-02-01"), 2);
});

test("moon position", () => {
  // Meeus, Astronomical Algorithms, example 47.a: 133.167 degrees
  assert.ok(Math.abs(moonLongitude(new Date("1992-04-12T00:00:00Z")) - 133.167) < 0.5);
  assert.equal(nakshatraOf(new Date("1992-04-12T00:00:00Z"))[0], "Ashlesha");
});

test("daily line picks an open habit", () => {
  const habits = [{ id: "german", label: "German" }];
  assert.match(dailyLine(new Date(), habits), /Do this first: German\./);
  assert.match(dailyLine(new Date(), habits, { german: true }), /list is done/);
});

test("calendar", () => {
  assert.deepEqual([weekDays("2027-01-03")[0], weekDays("2027-01-03")[6]], ["2026-12-28", "2027-01-03"]);
  const events = [
    { id: 1, date: "2026-12-29", time: "18:00", repeat: [1, 3] }, // Tuesday, repeats Tue + Thu
    { id: 2, date: "2026-12-31", time: "09:00" },
  ];
  assert.deepEqual(eventsOn(events, "2026-12-22"), []); // no repeats before the first date
  assert.deepEqual(eventsOn(events, "2026-12-31").map((e) => e.id), [2, 1]);
  assert.deepEqual(eventsOn(events, "2027-01-05").map((e) => e.id), [1]);
  assert.deepEqual(eventsOn(events, "2027-01-06"), []);
});
