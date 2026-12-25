// Daily line from the Moon's real position (sidereal, Lahiri). For motivation only.
const rad = (deg) => (deg * Math.PI) / 180;
const norm = (deg) => ((deg % 360) + 360) % 360;
const daysSinceJ2000 = (date) => (date.getTime() - Date.UTC(2000, 0, 1, 12)) / 86400000;

/** Tropical Moon longitude in degrees. Main periodic terms only, good to a few tenths of a degree. */
export function moonLongitude(date) {
  const d = daysSinceJ2000(date);
  const L = 218.316 + 13.176396 * d;
  const D = rad(297.85 + 12.190749 * d);  // elongation from the Sun
  const M = rad(357.529 + 0.98560028 * d); // Sun's anomaly
  const Mm = rad(134.963 + 13.064993 * d); // Moon's anomaly
  const F = rad(93.272 + 13.22935 * d);    // argument of latitude
  return norm(
    L + 6.289 * Math.sin(Mm) + 1.274 * Math.sin(2 * D - Mm) + 0.658 * Math.sin(2 * D)
      + 0.214 * Math.sin(2 * Mm) - 0.185 * Math.sin(M) - 0.114 * Math.sin(2 * F)
      + 0.059 * Math.sin(2 * D - 2 * Mm) + 0.057 * Math.sin(2 * D - M - Mm)
      + 0.053 * Math.sin(2 * D + Mm) + 0.046 * Math.sin(2 * D - M) - 0.041 * Math.sin(M - Mm)
  );
}

const NAKSHATRAS = [
  ["Ashwini", "swift"], ["Bharani", "fierce"], ["Krittika", "mixed"], ["Rohini", "fixed"],
  ["Mrigashira", "gentle"], ["Ardra", "sharp"], ["Punarvasu", "moving"], ["Pushya", "swift"],
  ["Ashlesha", "sharp"], ["Magha", "fierce"], ["Purva Phalguni", "fierce"], ["Uttara Phalguni", "fixed"],
  ["Hasta", "swift"], ["Chitra", "gentle"], ["Swati", "moving"], ["Vishakha", "mixed"],
  ["Anuradha", "gentle"], ["Jyeshtha", "sharp"], ["Mula", "sharp"], ["Purva Ashadha", "fierce"],
  ["Uttara Ashadha", "fixed"], ["Shravana", "moving"], ["Dhanishta", "moving"], ["Shatabhisha", "moving"],
  ["Purva Bhadrapada", "fierce"], ["Uttara Bhadrapada", "fixed"], ["Revati", "gentle"],
];

// Traditional nature of each nakshatra -> tone of the day, and which habits suit it (best first).
const TONES = {
  fixed:  { text: "Slow, steady day.",               habits: ["german", "study1", "micro"] },
  swift:  { text: "Quick day, good for short wins.", habits: ["micro", "apply", "movement", "german"] },
  gentle: { text: "Easy, friendly day.",             habits: ["linkedin", "content", "journal", "german"] },
  moving: { text: "Restless day, so keep moving.",   habits: ["gym", "movement", "german"] },
  fierce: { text: "High-energy day.",                habits: ["project", "study1", "micro", "german"] },
  sharp:  { text: "Focused day, good for hard things.", habits: ["study1", "study2", "micro", "german"] },
  mixed:  { text: "Mixed day, so keep the list short.", habits: ["german", "water", "journal"] },
};

export function nakshatraOf(date) {
  const ayanamsa = 23.853 + (daysSinceJ2000(date) / 365.25) * 0.01397;
  return NAKSHATRAS[Math.floor(norm(moonLongitude(date) - ayanamsa) / (360 / 27))];
}

/** One line for the day, pointing at a habit that is open in the current mode. */
export function dailyLine(date, habits, checked = {}) {
  const noon = new Date(date);
  noon.setHours(12, 0, 0, 0); // same line all day
  const [name, nature] = nakshatraOf(noon);
  const { text, habits: wanted } = TONES[nature];
  const open = habits.filter((h) => !checked[h.id]);
  const pick = wanted.map((id) => open.find((h) => h.id === id)).find(Boolean) || open[0];
  return `Moon in ${name}. ${text} ${pick ? `Do this first: ${pick.label}.` : "Your list is done, so rest."}`;
}
