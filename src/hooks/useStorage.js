import { useState, useEffect } from "react";
import { addDays, dateKey, weekKeyOf } from "../lib/dates";
import { coverMissedDays } from "../lib/streak";

// Firebase-ready architecture — to migrate later, replace the localStorage
// calls below with Firestore reads/writes. The hook interface stays identical.

/** Normalize legacy array or null localStorage values into an id-keyed map. */
export function normalizeIdMap(value, fallback = {}) {
  if (value == null || typeof value !== "object") return fallback;
  if (Array.isArray(value)) {
    return Object.fromEntries(
      value.filter((item) => item && item.id).map((item) => [item.id, item])
    );
  }
  return value;
}

// Exam dates saved before this day belong to the July 2026 season.
const EXAM_SEASON_START = "2026-10-01";

/** Drop last season's saved exam dates, so the current ones show instead. */
export function normalizeExams(value) {
  return Object.fromEntries(
    Object.entries(normalizeIdMap(value)).map(([id, exam]) => {
      if (!exam?.date || exam.date >= EXAM_SEASON_START) return [id, exam];
      const rest = { ...exam };
      delete rest.date;
      return [id, rest];
    })
  );
}

export function useStorage(key, defaultValue, normalize) {
  const [value, setValue] = useState(() => {
    try {
      const stored = localStorage.getItem(key);
      const parsed = stored !== null ? JSON.parse(stored) : defaultValue;
      return normalize ? normalize(parsed) : parsed;
    } catch {
      return defaultValue;
    }
  });

  useEffect(() => {
    try {
      localStorage.setItem(key, JSON.stringify(value));
    } catch {
      // localStorage may be unavailable (private mode, quota exceeded)
    }
  }, [key, value]);

  return [value, setValue];
}

export function useAppState() {
  const todayKey = dateKey();

  const [totalXP, setTotalXP]             = useStorage("sri_total_xp", 0);
  const [streak, setStreak]               = useStorage("sri_streak", 0);
  const [lastActive, setLastActive]       = useStorage("sri_last_active", "");
  const [jokerDays, setJokerDays]         = useStorage("sri_joker_days", []);
  const [dayData, setDayData]             = useStorage(`sri_day_${todayKey}`, { mode: null, checked: {} });
  const [projects, setProjects]           = useStorage("sri_projects", {}, normalizeIdMap);
  const [examSubjects, setExamSubjects]   = useStorage("sri_exams", {}, normalizeExams);
  const [contentItems, setContentItems]   = useStorage("sri_content", []);
  const [weeklyReviews, setWeeklyReviews] = useStorage("sri_reviews", []);
  const [weekXPLog, setWeekXPLog]         = useStorage("sri_week_xp", {});

  const [events, setEvents]               = useStorage("sri_events", []);
  const [goals, setGoals]                 = useStorage("sri_goals", []);

  // streak check on mount: jokers cover missed days, otherwise the streak resets
  useEffect(() => {
    if (!lastActive || streak === 0) return;
    const covered = coverMissedDays(lastActive, todayKey, jokerDays);
    if (covered === null) {
      setStreak(0);
    } else if (covered.length > 0) {
      setJokerDays(days => [...new Set([...days, ...covered])]);
      setLastActive(addDays(todayKey, -1));
    }
  }, [lastActive, streak, jokerDays, setStreak, setJokerDays, setLastActive, todayKey]);

  // auto-log XP per week
  const getWeekKey = () => weekKeyOf(todayKey);

  const selectMode = (mode) => {
    const prev = dayData.mode;
    if (prev !== mode) {
      setDayData({ mode, checked: {} });
    }
    if (lastActive !== todayKey) {
      setStreak(s => lastActive === addDays(todayKey, -1) ? s + 1 : 1);
      setLastActive(todayKey);
    }
  };

  const toggleHabit = (habitId, xp) => {
    const wasChecked = !!dayData.checked[habitId];
    const delta = wasChecked ? -xp : xp;
    setDayData(d => ({ ...d, checked: { ...d.checked, [habitId]: !wasChecked } }));
    setTotalXP(x => Math.max(0, x + delta));
    // track weekly XP
    const wk = getWeekKey();
    setWeekXPLog(log => ({ ...log, [wk]: Math.max(0, (log[wk] || 0) + delta) }));
  };

  const resetDay = () => setDayData({ mode: null, checked: {} });

  const updateProject = (id, updates) => {
    setProjects(prev => ({
      ...prev,
      [id]: { ...(prev[id] || {}), ...updates, lastUpdated: todayKey }
    }));
  };

  const updateExam = (id, updates) => {
    setExamSubjects(prev => ({ ...prev, [id]: { ...(prev[id] || {}), ...updates } }));
  };

  const addContentItem = (item) => {
    setContentItems(prev => [{ ...item, id: Date.now(), createdAt: todayKey }, ...prev]);
  };

  const updateContentItem = (id, updates) => {
    setContentItems(prev => prev.map(i => i.id === id ? { ...i, ...updates } : i));
  };

  const deleteContentItem = (id) => {
    setContentItems(prev => prev.filter(i => i.id !== id));
  };

  // adds a new event, or replaces the one with the same id
  const saveEvent = (event) => {
    setEvents(prev => event.id
      ? prev.map(e => e.id === event.id ? event : e)
      : [...prev, { ...event, id: Date.now() }]);
  };

  const deleteEvent = (id) => setEvents(prev => prev.filter(e => e.id !== id));

  const addGoal = (goal) => setGoals(prev => [...prev, { ...goal, id: Date.now(), current: 0 }]);

  const updateGoal = (id, updates) => {
    setGoals(prev => prev.map(g => g.id === id ? { ...g, ...updates } : g));
  };

  const deleteGoal = (id) => setGoals(prev => prev.filter(g => g.id !== id));

  const saveWeeklyReview = (review) => {
    setWeeklyReviews(prev => {
      const filtered = prev.filter(r => r.weekKey !== review.weekKey);
      return [review, ...filtered].slice(0, 12);
    });
  };

  // Export all data to JSON
  const exportData = () => {
    const data = {
      exportedAt: new Date().toISOString(),
      version: "2.0",
      totalXP, streak, lastActive, jokerDays,
      dayData, projects, examSubjects,
      contentItems, weeklyReviews, weekXPLog, events, goals,
    };
    const blob = new Blob([JSON.stringify(data, null, 2)], { type: "application/json" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = `sri-os-backup-${todayKey}.json`;
    a.click();
    URL.revokeObjectURL(url);
  };

  // Import data from JSON
  const importData = (file) => {
    const reader = new FileReader();
    reader.onload = (e) => {
      try {
        const data = JSON.parse(e.target.result);
        if (data.totalXP !== undefined) setTotalXP(data.totalXP);
        if (data.streak !== undefined) setStreak(data.streak);
        if (data.lastActive) setLastActive(data.lastActive);
        if (Array.isArray(data.jokerDays)) setJokerDays(data.jokerDays);
        if (data.projects) setProjects(normalizeIdMap(data.projects));
        if (data.examSubjects) setExamSubjects(normalizeExams(data.examSubjects));
        if (data.contentItems) setContentItems(data.contentItems);
        if (data.weeklyReviews) setWeeklyReviews(data.weeklyReviews);
        if (data.weekXPLog) setWeekXPLog(data.weekXPLog);
        if (data.events) setEvents(data.events);
        if (data.goals) setGoals(data.goals);
        alert("✅ Data imported successfully!");
      } catch { alert("❌ Invalid backup file."); }
    };
    reader.readAsText(file);
  };

  return {
    totalXP, streak, jokerDays, dayData, weekXPLog,
    projects, examSubjects, contentItems, weeklyReviews,
    selectMode, toggleHabit, resetDay,
    updateProject, updateExam,
    addContentItem, updateContentItem, deleteContentItem,
    events, saveEvent, deleteEvent, goals, addGoal, updateGoal, deleteGoal,
    saveWeeklyReview, exportData, importData,
    getWeekKey,
  };
}
