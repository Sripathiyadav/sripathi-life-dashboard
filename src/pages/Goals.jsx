import { useState } from "react";
import { GOAL_IDEAS } from "../data/constants";
import { Card, EmptyState, Label, ProgressRing, SectionHeader } from "../components/UI";

const INPUT = "w-full bg-gray-900 border border-gray-800 rounded-lg p-2 text-xs text-gray-200 focus:outline-none focus:border-gray-600";
const EMPTY = { title: "", target: 1, unit: "", why: "" };

export default function Goals({ appState }) {
  const { goals, addGoal, updateGoal, deleteGoal } = appState;
  const [form, setForm] = useState(null);

  const ideas = GOAL_IDEAS.filter(i => !goals.some(g => g.title === i.title));
  const doneCount = goals.filter(g => g.current >= g.target).length;

  const handleAdd = (e) => {
    e.preventDefault();
    if (!form.title.trim()) return;
    addGoal({ ...form, title: form.title.trim(), target: Math.max(1, +form.target || 1) });
    setForm(null);
  };

  return (
    <div className="space-y-3 pb-6">
      <SectionHeader title="🎯 2027 Goals" sub={goals.length ? `${doneCount} of ${goals.length} reached` : "Pick 3 to 5. Fewer goals get finished."} />

      {goals.length === 0 && !form && (
        <EmptyState emoji="🎯" title="No goals yet" sub="Write your own, or start from an idea below" />
      )}

      {goals.map(g => {
        const pct = Math.min(100, Math.round((g.current / g.target) * 100));
        const reached = g.current >= g.target;
        return (
          <Card key={g.id}>
            <div className="flex items-center gap-3">
              <ProgressRing pct={pct} size={46} color={reached ? "#639922" : "#7f77dd"}>{reached ? "✓" : `${pct}%`}</ProgressRing>
              <div className="flex-1 min-w-0">
                <div className="text-sm font-semibold text-white">{g.title}</div>
                <div className="text-xs text-gray-500 mt-0.5">{g.current} / {g.target} {g.unit}</div>
                {g.why && <div className="text-xs text-gray-600 mt-0.5">{g.why}</div>}
              </div>
              <button onClick={() => updateGoal(g.id, { current: Math.max(0, g.current - 1) })}
                className="btn-ghost" aria-label={`Lower ${g.title}`}>−</button>
              <button onClick={() => updateGoal(g.id, { current: Math.min(g.target, g.current + 1) })}
                className="btn-primary" aria-label={`Raise ${g.title}`}>+</button>
            </div>
            <div className="text-right mt-2">
              <button onClick={() => window.confirm(`Delete "${g.title}"?`) && deleteGoal(g.id)}
                className="text-xs text-gray-600 hover:text-red-500">delete</button>
            </div>
          </Card>
        );
      })}

      {form ? (
        <Card>
          <form className="space-y-3" onSubmit={handleAdd}>
            <div>
              <Label>Goal</Label>
              <input value={form.title} autoFocus aria-label="Goal" placeholder="e.g. Work out 100 times"
                onChange={e => setForm({ ...form, title: e.target.value })} className={INPUT} />
            </div>
            <div className="grid grid-cols-2 gap-2">
              <div>
                <Label>Target number</Label>
                <input type="number" min={1} value={form.target} aria-label="Target number"
                  onChange={e => setForm({ ...form, target: e.target.value })} className={INPUT} />
              </div>
              <div>
                <Label>Counted in</Label>
                <input value={form.unit} aria-label="Counted in" placeholder="workouts"
                  onChange={e => setForm({ ...form, unit: e.target.value })} className={INPUT} />
              </div>
            </div>
            <div>
              <Label>Why it matters (optional)</Label>
              <input value={form.why} aria-label="Why it matters"
                onChange={e => setForm({ ...form, why: e.target.value })} className={INPUT} />
            </div>
            <div className="flex gap-2">
              <button type="submit" className="btn-primary flex-1">Add goal</button>
              <button type="button" onClick={() => setForm(null)} className="btn-ghost flex-1">Cancel</button>
            </div>
          </form>
        </Card>
      ) : (
        <button onClick={() => setForm(EMPTY)} className="btn-primary w-full">+ Add a goal</button>
      )}

      {ideas.length > 0 && (
        <Card>
          <Label>Ideas from your projects</Label>
          {ideas.map(i => (
            <div key={i.title} className="flex items-center gap-3 py-1.5">
              <span className="flex-1 text-xs text-gray-300">{i.title}</span>
              <button onClick={() => addGoal({ ...EMPTY, ...i })} className="text-xs text-purple-400">+ Add</button>
            </div>
          ))}
        </Card>
      )}
    </div>
  );
}
