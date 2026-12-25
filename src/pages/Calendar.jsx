import { useState } from "react";
import { EXAM_SUBJECTS, PROJECTS, todayKey } from "../data/constants";
import { addDays } from "../lib/dates";
import { WEEKDAYS, eventsOn, weekDays, weekdayOf } from "../lib/calendar";
import { Card, Label, SectionHeader } from "../components/UI";

const INPUT = "w-full bg-gray-900 border border-gray-800 rounded-lg p-2 text-xs text-gray-200 focus:outline-none focus:border-gray-600";
const formatDay = (key, opts) => new Date(key).toLocaleDateString("en-DE", { timeZone: "UTC", ...opts });

/** Exams and project deadlines, shown read-only next to the user's own plans. */
function fixedDates(examSubjects, projects) {
  const exams = EXAM_SUBJECTS.map(s => ({ ...s, ...examSubjects[s.id] }))
    .filter(s => s.date && !s.done)
    .map(s => ({ id: s.id, date: s.date, title: `📚 ${s.name} exam`, color: "#E24B4A" }));
  const deadlines = PROJECTS.filter(p => p.id !== "exams")
    .map(p => ({ ...p, ...projects[p.id] }))
    .filter(p => p.deadline && p.status !== "✅ Done" && p.status !== "⏸️ Paused")
    .map(p => ({ id: p.id, date: p.deadline, title: `${p.icon} ${p.label} deadline`, color: p.color }));
  return [...exams, ...deadlines];
}

function EventForm({ initial, onSave, onDelete, onCancel }) {
  const [form, setForm] = useState(initial);
  const set = (patch) => setForm(f => ({ ...f, ...patch }));
  const toggleDay = (i) =>
    set({ repeat: form.repeat.includes(i) ? form.repeat.filter(d => d !== i) : [...form.repeat, i] });
  const canSave = form.title.trim() && form.date;

  return (
    <Card style={{ borderColor: "#7f77dd55" }}>
      <form className="space-y-3" onSubmit={e => { e.preventDefault(); if (canSave) onSave({ ...form, title: form.title.trim() }); }}>
        <input value={form.title} onChange={e => set({ title: e.target.value })} aria-label="Plan"
          placeholder="What's the plan?" autoFocus className={INPUT} />
        <div className="grid grid-cols-2 gap-2">
          <div>
            <Label>Day</Label>
            <input type="date" value={form.date} aria-label="Day" onChange={e => set({ date: e.target.value })} className={INPUT} />
          </div>
          <div>
            <Label>Time (optional)</Label>
            <input type="time" value={form.time} aria-label="Time" onChange={e => set({ time: e.target.value })} className={INPUT} />
          </div>
        </div>
        <div>
          <Label>Repeat every week on</Label>
          <div className="flex gap-1">
            {WEEKDAYS.map((d, i) => {
              const on = form.repeat.includes(i);
              return (
                <button key={d} type="button" onClick={() => toggleDay(i)} aria-pressed={on}
                  className="flex-1 text-xs py-1.5 rounded-lg"
                  style={{ background: on ? "#7f77dd" : "#1a1a1a", color: on ? "#fff" : "#777" }}>
                  {d}
                </button>
              );
            })}
          </div>
        </div>
        <div className="flex gap-2">
          <button type="submit" disabled={!canSave} className="btn-primary flex-1" style={{ opacity: canSave ? 1 : 0.4 }}>Save</button>
          <button type="button" onClick={onCancel} className="btn-ghost flex-1">Cancel</button>
          {onDelete && <button type="button" onClick={onDelete} className="btn-ghost" style={{ color: "#E24B4A" }}>Delete</button>}
        </div>
      </form>
    </Card>
  );
}

export default function Calendar({ appState }) {
  const { events, saveEvent, deleteEvent, examSubjects, projects } = appState;
  const today = todayKey();
  const [anchor, setAnchor] = useState(today);
  const [editing, setEditing] = useState(null);

  const days = weekDays(anchor);
  const fixed = fixedDates(examSubjects, projects);
  const close = () => setEditing(null);

  return (
    <div className="space-y-3 pb-6">
      <SectionHeader title="🗓️ Week" sub="Your plans, exams and deadlines" />

      <div className="flex items-center gap-2">
        <button onClick={() => setAnchor(addDays(anchor, -7))} className="btn-ghost" aria-label="Previous week">‹</button>
        <button onClick={() => setAnchor(today)} className="flex-1 text-sm text-gray-300">
          {formatDay(days[0], { day: "numeric", month: "short" })} – {formatDay(days[6], { day: "numeric", month: "short", year: "numeric" })}
          {!days.includes(today) && <span className="text-xs text-purple-400 ml-2">back to today</span>}
        </button>
        <button onClick={() => setAnchor(addDays(anchor, 7))} className="btn-ghost" aria-label="Next week">›</button>
      </div>

      {days.map(day => {
        const own = eventsOn(events, day);
        const isToday = day === today;
        return (
          <Card key={day} style={{ borderColor: isToday ? "#7f77dd" : undefined }}>
            <div className="flex items-center justify-between">
              <span className="text-xs font-medium" style={{ color: isToday ? "#a9a3ee" : "#999" }}>
                {WEEKDAYS[weekdayOf(day)]} {formatDay(day, { day: "numeric" })}{isToday && " · today"}
              </span>
              <button onClick={() => setEditing({ title: "", date: day, time: "", repeat: [], openOn: day })}
                className="text-lg leading-none text-gray-500 px-2" aria-label={`Add a plan on ${day}`}>+</button>
            </div>
            <div className="space-y-1">
              {fixed.filter(f => f.date === day).map(f => (
                <div key={f.id} className="text-xs font-medium p-2 mt-1 rounded-lg" style={{ background: f.color + "22", color: f.color }}>
                  {f.title}
                </div>
              ))}
              {own.map(ev => (
                <button key={ev.id} onClick={() => setEditing({ ...ev, openOn: day })}
                  className="w-full text-left text-xs p-2 mt-1 rounded-lg flex gap-2" style={{ background: "#7f77dd1c", color: "#ddd" }}>
                  {ev.time && <span className="text-purple-400">{ev.time}</span>}
                  <span className="flex-1">{ev.title}</span>
                  {ev.repeat.length > 0 && <span title="Repeats weekly">🔁</span>}
                </button>
              ))}
            </div>
            {editing?.openOn === day && (
              <div className="mt-2">
                <EventForm key={editing.id || day} initial={editing} onCancel={close}
                  onSave={({ id, title, date, time, repeat }) => { saveEvent({ id, title, date, time, repeat }); setAnchor(date); close(); }}
                  onDelete={editing.id && (() => { deleteEvent(editing.id); close(); })} />
              </div>
            )}
          </Card>
        );
      })}
    </div>
  );
}
