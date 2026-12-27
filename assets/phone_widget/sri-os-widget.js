// Today's to-dos from Sri OS, for the Scriptable app on the iPhone.
// Copy it from Settings in Sri OS, which fills in the secret key.

const ADDRESS =
  "https://firestore.googleapis.com/v1/projects/life-os-d30c0/databases/(default)/documents/widgets/WIDGET_KEY";
const REFRESH_MINUTES = 15;

/// How many to-dos fit, by the size of the widget.
const ROWS = { small: 5, medium: 5, large: 13 };

const WHITE = new Color("#FFFFFF");
const GREY = new Color("#C7C7C7");
const ROSE = new Color("#EBA7B3");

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

/// Sri OS may not have been opened today: then nothing is ticked yet, and only
/// the open extra to-dos are left.
function forToday(summary) {
  const today = dateKey(new Date());
  summary.extras ??= []; // until Sri OS has sent them for the first time
  if (summary.date < today) {
    for (const habit of summary.habits) habit.done = false;
    summary.mainTask = { text: "", done: false };
    summary.extras = summary.extras.filter((extra) => !extra.done);
  }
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

/// The main task, the extra to-dos and the habits, with the open ones first.
function todosOf(summary) {
  const { mainTask, extras, habits } = summary;
  const all = [
    ...(mainTask.text ? [{ ...mainTask, isMain: true }] : []),
    ...extras,
    ...habits.map((habit) => ({ text: habit.label, done: habit.done })),
  ];
  return [...all.filter((todo) => !todo.done), ...all.filter((todo) => todo.done)];
}

// --- Screen ---------------------------------------------------------------

function addLine(stack, text, { size = 12, color = WHITE, bold = false } = {}) {
  const line = stack.addText(text);
  line.font = bold ? Font.semiboldSystemFont(size) : Font.systemFont(size);
  line.textColor = color;
  line.lineLimit = 1;
  return line;
}

function addHeader(widget, summary, todos, size) {
  const done = todos.filter((todo) => todo.done).length;
  const row = widget.addStack();
  row.centerAlignContent();
  addLine(row, "Today", { size: 14, bold: true });
  row.addSpacer();
  if (size !== "small" && summary.exam) {
    const days = daysUntil(summary.exam.date);
    const when = days === 0 ? "today" : `in ${days} ${days === 1 ? "day" : "days"}`;
    addLine(row, `${summary.exam.name} ${when}`, { color: GREY });
    row.addSpacer();
  }
  addLine(row, `${done}/${todos.length}`, { size: 14, color: ROSE, bold: true });
}

function addTodos(stack, todos) {
  const column = stack.addStack();
  column.layoutVertically();
  column.spacing = 4;
  for (const todo of todos) {
    const row = column.addStack();
    row.spacing = 5;
    if (todo.more) {
      addLine(row, `+${todo.more} more`, { color: GREY });
      continue;
    }
    addLine(row, todo.done ? "✓" : "○", {
      size: 13,
      color: todo.done ? GREY : ROSE,
    });
    addLine(row, todo.text, {
      size: 13,
      color: todo.done ? GREY : WHITE,
      bold: todo.isMain,
    });
  }
  return column;
}

/// The to-dos that fit. The last line says how many are left out.
function thatFit(todos, count) {
  if (todos.length <= count) return todos;
  return [...todos.slice(0, count - 1), { more: todos.length - count + 1 }];
}

function build(summary, size) {
  const widget = new ListWidget();
  widget.backgroundColor = new Color("#000000");
  widget.setPadding(14, 14, 14, 14);
  widget.refreshAfterDate = new Date(Date.now() + REFRESH_MINUTES * 60000);
  if (!summary) {
    addLine(widget, "Sri OS", { size: 13, bold: true });
    widget.addSpacer(6);
    addLine(widget, "Nothing to show.", { color: GREY });
    addLine(widget, "Check Settings.", { color: GREY });
    return widget;
  }
  const todos = todosOf(summary);
  const rows = ROWS[size] ?? ROWS.medium;
  addHeader(widget, summary, todos, size);
  widget.addSpacer(8);
  if (size === "medium" && todos.length > rows) {
    const shown = thatFit(todos, rows * 2);
    const columns = widget.addStack();
    columns.spacing = 12;
    for (const part of [shown.slice(0, rows), shown.slice(rows)]) {
      addTodos(columns, part).size = new Size(142, 0); // 0: as high as needed
    }
  } else {
    addTodos(widget, thatFit(todos, rows));
  }
  widget.addSpacer();
  return widget;
}

const size = config.widgetFamily ?? "medium";
const widget = build(await loadSummary(), size);
Script.setWidget(widget);
if (!config.runsInWidget) await widget.presentMedium();
Script.complete();
