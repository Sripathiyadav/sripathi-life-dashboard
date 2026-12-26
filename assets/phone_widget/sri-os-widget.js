// Sri OS widget for the Scriptable app on the iPhone.
// Copy it from Settings in Sri OS, which fills in the secret key.

const ADDRESS =
  "https://firestore.googleapis.com/v1/projects/life-os-d30c0/databases/(default)/documents/widgets/WIDGET_KEY";
const REFRESH_MINUTES = 15;

const WHITE = new Color("#FFFFFF");
const GREY = new Color("#9AA3AC");
const GREEN = new Color("#9BE0C8");

// --- Data -----------------------------------------------------------------

const files = FileManager.local();
const saved = files.joinPath(files.documentsDirectory(), "sri-os-widget.json");

/// The summary from Sri OS. Without internet it is the last one.
async function loadSummary() {
  let text;
  try {
    const request = new Request(ADDRESS);
    request.timeoutInterval = 10;
    const answer = await request.loadJSON();
    // Turned off in Sri OS, so the copy on the iPhone has to go too.
    if (answer.error?.code === 404) {
      if (files.fileExists(saved)) files.remove(saved);
      return null;
    }
    text = answer.fields.json.stringValue;
    files.writeString(saved, text);
  } catch (error) {
    if (!files.fileExists(saved)) return null;
    text = files.readString(saved);
  }
  return forToday(JSON.parse(text));
}

/// Sri OS may not have been opened today: then nothing is ticked yet.
function forToday(summary) {
  const today = dateKey(new Date());
  if (summary.date < today) {
    for (const habit of summary.habits) habit.done = false;
    summary.mainTask = { text: "", done: false };
  }
  summary.plans = summary.plans.filter((plan) => plan.date >= today);
  if (summary.exam && summary.exam.date < today) summary.exam = null;
  return summary;
}

function dateKey(date) {
  const two = (n) => String(n).padStart(2, "0");
  return `${date.getFullYear()}-${two(date.getMonth() + 1)}-${two(date.getDate())}`;
}

/// Noon, so that a clock change never moves the day.
const noon = (key) => new Date(`${key}T12:00:00`);
const daysUntil = (key) =>
  Math.round((noon(key) - noon(dateKey(new Date()))) / 86400000);

function dayName(key) {
  const days = daysUntil(key);
  if (days === 0) return "Today";
  if (days === 1) return "Tomorrow";
  return noon(key).toLocaleDateString("en-GB", {
    weekday: "short",
    day: "numeric",
    month: "short",
  });
}

// --- Screen ---------------------------------------------------------------

function addLine(stack, text, { size = 12, color = WHITE, bold = false } = {}) {
  const line = stack.addText(text);
  line.font = bold ? Font.semiboldSystemFont(size) : Font.systemFont(size);
  line.textColor = color;
  line.lineLimit = 1;
  return line;
}

function addColumn(stack) {
  const column = stack.addStack();
  column.layoutVertically();
  column.spacing = 3;
  return column;
}

/// How far the day is: habits, main task and streak.
function addDay(stack, summary) {
  const done = summary.habits.filter((habit) => habit.done).length;
  addLine(stack, "Sri OS", { size: 13, bold: true });
  const number = addLine(stack, `${done}/${summary.habits.length}`, {
    size: 34,
    color: done === summary.habits.length ? GREEN : WHITE,
  });
  number.minimumScaleFactor = 0.6;
  addLine(stack, "habits today", { color: GREY });
  stack.addSpacer();
  if (summary.mainTask.text) {
    addLine(stack, summary.mainTask.text, {
      color: summary.mainTask.done ? GREEN : WHITE,
    });
  }
  addLine(stack, `🔥 ${summary.streak} days`, { color: GREY });
}

function addNext(stack, summary, count) {
  if (summary.exam) {
    const days = daysUntil(summary.exam.date);
    addLine(stack, `📚 ${summary.exam.name}`, { bold: true });
    addLine(stack, days === 0 ? "today" : `in ${days} days`, { color: GREY });
    stack.addSpacer(4);
  }
  for (const plan of summary.plans.slice(0, count)) {
    addLine(stack, plan.title);
    addLine(stack, `${dayName(plan.date)} ${plan.time}`.trim(), {
      size: 11,
      color: GREY,
    });
  }
  if (!summary.plans.length) addLine(stack, "No plans ahead", { color: GREY });
}

function addHabits(stack, summary) {
  for (const habit of summary.habits) {
    addLine(stack, `${habit.done ? "✓" : habit.icon} ${habit.label}`, {
      size: 13,
      color: habit.done ? GREEN : WHITE,
    });
  }
}

function build(summary, size) {
  const widget = new ListWidget();
  widget.backgroundColor = new Color("#0A0C0F");
  widget.setPadding(14, 14, 14, 14);
  widget.refreshAfterDate = new Date(Date.now() + REFRESH_MINUTES * 60000);
  if (!summary) {
    addLine(widget, "Sri OS", { size: 13, bold: true });
    widget.addSpacer(6);
    addLine(widget, "Nothing to show.", { color: GREY });
    addLine(widget, "Check Settings.", { color: GREY });
    return widget;
  }
  if (size === "small") {
    addDay(widget, summary);
    return widget;
  }
  const columns = widget.addStack();
  columns.spacing = 16;
  const day = addColumn(columns);
  day.size = new Size(100, 0); // 0 means as high as it needs
  addDay(day, summary);
  columns.addSpacer();
  addNext(addColumn(columns), summary, 2);
  columns.addSpacer();
  if (size === "large") {
    widget.addSpacer(12);
    addHabits(addColumn(widget), summary);
    widget.addSpacer();
  }
  return widget;
}

const size = config.widgetFamily ?? "medium";
const widget = build(await loadSummary(), size);
Script.setWidget(widget);
if (!config.runsInWidget) await widget.presentMedium();
Script.complete();
