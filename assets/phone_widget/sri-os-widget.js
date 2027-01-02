// Today's to-dos from Sri OS, for the Scriptable app on the iPhone.
// Copy it from Settings in Sri OS, which fills in the secret key.
// A tap on a to-do ticks it off, a tap anywhere else opens Sri OS.
// It also keeps the calendar "Sri OS" on the iPhone the same as your plans, and
// sends your other events to Sri OS.

const ADDRESS =
  "https://firestore.googleapis.com/v1/projects/life-os-d30c0/databases/(default)/documents/widgets/WIDGET_KEY";
const SITE = "https://sripathi-os.netlify.app";
const REFRESH_MINUTES = 15;
const CALENDAR = "Sri OS";

const WHITE = new Color("#FFFFFF");
const GREY = new Color("#C7C7C7");
const ROSE = new Color("#EBA7B3");
const BURGUNDY = new Color("#6D001A");

// --- Data -----------------------------------------------------------------

const files = FileManager.local();
const pathOf = (name) => files.joinPath(files.documentsDirectory(), name);
const SUMMARY_FILE = pathOf("sri-os-widget.json");
const STATE_FILE = pathOf("sri-os-widget-state.json");
const CALENDAR_FILE = pathOf("sri-os-calendar.json");

function readFile(path, fallback) {
  // Scriptable reads a missing file as null, without an error.
  if (!files.fileExists(path)) return fallback;
  try {
    return JSON.parse(files.readString(path));
  } catch {
    return fallback;
  }
}

const saveFile = (path, value) => files.writeString(path, JSON.stringify(value));

/// What was tapped here: the ticks that Sri OS may not know yet, and the day
/// that the calendar shows.
const loadState = () => readFile(STATE_FILE, { ticks: [] });
const changeState = (change) => saveFile(STATE_FILE, { ...loadState(), ...change });

/// What Sri OS sent last, or null when the widget is turned off there. Without
/// internet it is the copy on the iPhone.
async function loadSummary() {
  try {
    const request = new Request(ADDRESS);
    request.timeoutInterval = 10;
    const answer = await request.loadJSON();
    if (answer.error?.code === 404) {
      for (const file of [SUMMARY_FILE, STATE_FILE, CALENDAR_FILE]) {
        if (files.fileExists(file)) files.remove(file);
      }
      return null;
    }
    const summary = JSON.parse(answer.fields.json.stringValue);
    saveFile(SUMMARY_FILE, { ...summary, savedAt: Date.parse(answer.updateTime) });
  } catch (error) {
    console.log(error);
  }
  const summary = readFile(SUMMARY_FILE, null);
  return summary && forToday(summary);
}

/// Sri OS may not have been opened today: then no habit is ticked yet, and the
/// main task is still to be chosen.
function forToday(summary) {
  summary.extras ??= [];
  if (summary.date < dateKey(new Date())) {
    for (const habit of summary.habits) habit.done = false;
    summary.mainTask = { text: "", done: false };
  }
  return summary;
}

/// Writes one document next to the summary. Gives back when it was saved, or
/// undefined when that did not work.
async function send(path, texts) {
  try {
    const request = new Request(`${ADDRESS}/${path}`);
    request.method = "PATCH";
    request.timeoutInterval = 10;
    request.headers = { "Content-Type": "application/json" };
    const fields = {};
    for (const name in texts) fields[name] = { stringValue: texts[name] };
    request.body = JSON.stringify({ fields });
    const answer = await request.loadJSON();
    if (answer.updateTime) return Date.parse(answer.updateTime);
    console.log(answer);
  } catch (error) {
    console.log(error);
  }
}

/// Sends the ticks that Sri OS has not got yet. Without internet they wait for
/// the next time.
async function sendTicks() {
  for (const tick of loadState().ticks.filter((tick) => !tick.sentAt)) {
    const { todo, date } = tick;
    const name = encodeURIComponent(`${date}_${todo}`);
    const sentAt = await send(`ticks/${name}`, { todo, date });
    if (!sentAt) continue;
    // Read again, because another tap may have come in between.
    const ticks = loadState().ticks.map((other) =>
      other.todo === todo && other.date === date ? { ...other, sentAt } : other,
    );
    changeState({ ticks });
  }
}

/// The open to-dos: `today` has the main task and the habits.
function openTodos(summary) {
  const today = dateKey(new Date());
  // Whatever Sri OS sends after a tick already counts it.
  const ticks = loadState().ticks.filter(
    (tick) => !tick.sentAt || tick.sentAt > summary.savedAt,
  );
  changeState({ ticks });

  const isOpen = (todo) =>
    !todo.done &&
    !ticks.some(
      (tick) =>
        tick.todo === todo.id &&
        (tick.date === today || todo.id.startsWith("extra:")),
    );
  const { mainTask, habits, extras } = summary;
  return {
    today: [
      ...(mainTask.text ? [{ ...mainTask, id: "main" }] : []),
      ...habits.map((habit) => ({ ...habit, text: habit.label })),
    ].filter(isOpen),
    extras: extras.filter(isOpen),
  };
}

// --- Calendar -------------------------------------------------------------

const DAYS_AHEAD = 13;

function dateKey(date) {
  const two = (n) => String(n).padStart(2, "0");
  return `${date.getFullYear()}-${two(date.getMonth() + 1)}-${two(date.getDate())}`;
}

/// Midnight, some days from now.
function dayFromNow(days) {
  const now = new Date();
  return new Date(now.getFullYear(), now.getMonth(), now.getDate() + days);
}

/// The arrows only move the calendar for a moment, then it is back on today.
function shownDay() {
  const { day, dayUntil } = loadState();
  return dayUntil > Date.now() ? day : 0;
}

/// 9am, or 9:30am.
function clock(hours, minutes) {
  const rest = minutes ? `:${String(minutes).padStart(2, "0")}` : "";
  return `${hours % 12 || 12}${rest}${hours < 12 ? "am" : "pm"}`;
}

const clockOf = (date) => clock(date.getHours(), date.getMinutes());

/// What the calendar of the iPhone has on that day, without the plans from
/// Sri OS.
async function phoneEvents(summary, day) {
  const start = dayFromNow(day);
  const end = dayFromNow(day + 1);
  try {
    const events = await CalendarEvent.between(start, end);
    const isPlan = (event) =>
      (summary.calendar ?? []).some(
        ({ id, date }) => id === idOf(event) && date === dateKey(event.startDate),
      );
    return events.filter((event) => !isPlan(event)).map((event) => {
      const isAllDay =
        event.isAllDay || (event.startDate <= start && event.endDate >= end);
      return {
        order: isAllDay ? "" : event.startDate.toTimeString().slice(0, 5),
        time: isAllDay
          ? ""
          : `${clockOf(event.startDate)} – ${clockOf(event.endDate)}`,
        title: event.title,
      };
    });
  } catch (error) {
    console.log(error); // no access to the calendar
    return [];
  }
}

/// The plans and the exam from Sri OS, and the calendar of the iPhone.
async function eventsOn(summary, day) {
  const key = dateKey(dayFromNow(day));
  const changed = changedOnPhone(summary);
  const plans = summary.plans
    .filter((plan) => plan.date === key)
    .filter((plan) => !changed.some((other) => isSame(other, plan)))
    .map(({ time, title }) => ({
      order: time,
      time: time && clock(...time.split(":").map(Number)),
      title,
    }));
  const exam =
    summary.exam?.date === key
      ? [{ order: "", time: "", title: `${summary.exam.name} exam` }]
      : [];
  return [...exam, ...plans, ...(await phoneEvents(summary, day))].sort((a, b) =>
    a.order.localeCompare(b.order),
  );
}

// --- The same plans in the calendar of the iPhone -------------------------

// A plan that is gone this long was deleted. Before that, the iPhone may only
// be loading its calendar.
const GONE_MINUTES = 10;
// A widget has little time. The rest follows at the next refresh.
const MAX_WRITES = config.runsInWidget ? 40 : 1000;

/// `plans` has every plan by id as it was last written to the calendar, or sent
/// from there. `sent` is what Sri OS got of the other events.
const loadCalendarState = () => readFile(CALENDAR_FILE, { plans: {}, sent: "" });

/// The id at the end of the notes says which plan an event belongs to.
const ID = /^From Sri OS #(\S+)$/m;
const idOf = (event) => ID.exec(event.notes ?? "")?.[1];

const titleOf = (event) => (event.title ?? "").trim() || "New event";

/// An event the way Sri OS writes a plan.
const planOf = (event) => ({
  title: titleOf(event),
  date: dateKey(event.startDate),
  time: event.isAllDay ? "" : event.startDate.toTimeString().slice(0, 5),
});

const isSame = (a, b) =>
  a.title.trim() === b.title.trim() && a.date === b.date && a.time === b.time;

/// In another time zone an event has a new time, but nobody moved it.
const wasChanged = (event, last) => {
  const plan = planOf(event);
  return (
    !isSame(plan, last) &&
    (plan.title !== last.title.trim() || event.startDate.getTime() !== last.at)
  );
};

function writePlan(event, { id, title, date, time }) {
  const [year, month, day] = date.split("-").map(Number);
  const [hours, minutes] = (time || "00:00").split(":").map(Number);
  const isNew = !event.notes;
  const wasAllDay = event.isAllDay;
  const length = event.endDate - event.startDate;
  const start = new Date(year, month - 1, day, hours, minutes);
  const isHourLong = isNew || wasAllDay || !time;
  event.title = title;
  event.isAllDay = !time;
  event.startDate = start;
  event.endDate = new Date(start.getTime() + (isHourLong ? 3600000 : length));
  if (isNew) event.notes = `From Sri OS #${id}`;
  event.save();
}

/// The plans that were changed or deleted here, as Sri OS still has them.
function changedOnPhone(summary) {
  const { plans } = loadCalendarState();
  return (summary.calendar ?? []).filter(({ id }) => {
    const last = plans[id];
    return last && (last.isGone || last.goneSince || last.sentAt > summary.savedAt);
  });
}

/// The events made from plans, by id. Extra ones are cleaned up.
async function findCopies(calendar) {
  const events = await CalendarEvent.between(
    dayFromNow(-400),
    dayFromNow(800),
    [calendar],
  );
  // Always the same order, so that two widgets never remove different ones.
  events.sort(
    (a, b) =>
      a.identifier.localeCompare(b.identifier) || a.startDate - b.startDate,
  );
  const copies = new Map();
  for (const event of events) {
    const id = idOf(event);
    if (!id) continue;
    const first = copies.get(id);
    if (!first) {
      copies.set(id, event);
    } else if (first.identifier === event.identifier) {
      // You made it repeat here: the same event on a later day.
    } else if (isSame(planOf(first), planOf(event))) {
      event.remove();
    } else {
      event.notes = event.notes.replace(ID, "").trim(); // You copied it: now it is an event of its own.
      event.save();
    }
  }
  return copies;
}

/// Makes the calendar "Sri OS" the same as the plans. What you changed there
/// goes to Sri OS instead.
async function syncPlans(summary, calendar, state) {
  const copies = await findCopies(calendar);
  const today = dateKey(new Date());
  const wanted = new Map(summary.calendar.map((plan) => [plan.id, plan]));
  const known = Object.keys(state.plans).filter((id) => !state.plans[id].isGone);
  // Another or an emptied calendar: nobody deletes every plan one by one.
  if (
    state.calendar !== calendar.identifier ||
    (known.length > 1 && !known.some((id) => copies.has(id)))
  ) {
    state.calendar = calendar.identifier;
    state.plans = {};
  }
  const { plans } = state;
  let writes = 0;

  for (const id of new Set([...wanted.keys(), ...copies.keys(), ...Object.keys(plans)])) {
    const plan = wanted.get(id);
    const copy = copies.get(id);
    const last = plans[id];
    // A plan from before today is not sent any more, but can still be moved.
    const isOver = last && !last.isGone && last.date < today;

    if (!plan && !(copy && isOver)) {
      if (copy && dateKey(copy.startDate) >= today) copy.remove();
      if (!copy || last) delete plans[id];
      continue;
    }
    if (copy) {
      delete last?.goneSince;
      const now = { ...planOf(copy), at: copy.startDate.getTime() };
      if (plan && isSame(now, plan)) {
        plans[id] = { ...now, isFixed: plan.isFixed };
        continue;
      }
      if (last && !last.isFixed && wasChanged(copy, last)) {
        const { title, date, time } = now;
        const sentAt = await send(`plans/${id}`, { title, date, time });
        if (sentAt) plans[id] = { ...now, sentAt };
        continue;
      }
    } else if (last && !last.isGone && !isOver) {
      last.goneSince ??= Date.now();
      if (Date.now() - last.goneSince < GONE_MINUTES * 60000) continue;
      const sentAt = last.isFixed
        ? 0
        : await send(`plans/${id}`, { title: "", date: last.date, time: "" });
      if (sentAt !== undefined) plans[id] = { ...last, isGone: true, sentAt };
      continue;
    }

    // From here on, Sri OS is right.
    if (!plan || last?.sentAt > summary.savedAt) continue;
    if (last && (last.isFixed || !last.isGone) && isSame(plan, last)) continue;
    if ((!copy && plan.date < today) || writes >= MAX_WRITES) continue;
    writes++;
    const event = copy ?? new CalendarEvent();
    if (!copy) event.calendar = calendar;
    writePlan(event, plan);
    copies.set(id, event);
    plans[id] = {
      title: plan.title,
      date: plan.date,
      time: plan.time,
      isFixed: plan.isFixed,
      at: event.startDate.getTime(),
    };
  }
  return copies;
}

/// Sends the events from your own calendars. Holidays and other calendars that
/// you only follow stay here.
async function sendEvents(calendars, copies, state) {
  const own = calendars.filter(
    (calendar) => calendar.allowsContentModifications && !calendar.isSubscribed,
  );
  if (!own.length) return;
  const found = await CalendarEvent.between(dayFromNow(-7), dayFromNow(91), own);
  const events = found
    .filter((event) => {
      const copy = copies.get(idOf(event));
      return copy?.startDate.getTime() !== event.startDate.getTime();
    })
    .map((event) => {
      const plan = planOf(event);
      const end = event.endDate.getTime() - 1;
      const isLong = event.isAllDay || end - event.startDate >= 86400000;
      const until = dateKey(new Date(end));
      return {
        ...plan,
        title: plan.title.slice(0, 200),
        time: isLong ? "" : plan.time,
        until: isLong && until > plan.date ? until : "",
      };
    })
    .sort((a, b) =>
      `${a.date} ${a.time} ${a.title}`.localeCompare(`${b.date} ${b.time} ${b.title}`),
    )
    .slice(0, 400);
  const json = JSON.stringify(events);
  // With a new key, everything is sent again.
  if (state.sent === ADDRESS + json) return;
  if (await send("calendar/phone", { json })) state.sent = ADDRESS + json;
}

async function syncCalendar(summary) {
  const state = loadCalendarState();
  let isMissing = false;
  try {
    const calendars = await Calendar.forEvents();
    const calendar = calendars.find(
      ({ title, allowsContentModifications }) =>
        allowsContentModifications &&
        title.trim().toLowerCase() === CALENDAR.toLowerCase(),
    );
    isMissing = !calendar;
    // Summaries from before the calendar have no list for it.
    const copies =
      calendar && summary.calendar
        ? await syncPlans(summary, calendar, state)
        : new Map();
    await sendEvents(calendars, copies, state);
  } catch (error) {
    console.log(error); // no access to the calendar
  }
  saveFile(CALENDAR_FILE, state);
  if (isMissing && !config.runsInWidget) await explainCalendar();
}

async function explainCalendar() {
  const alert = new Alert();
  alert.title = `No calendar called ${CALENDAR}`;
  alert.message =
    "To see your plans in Apple Calendar, open the Calendar app, tap " +
    `Calendars, then Add Calendar, and name it ${CALENDAR}. Then run this again.`;
  alert.addAction("OK");
  await alert.presentAlert();
}

// --- Screen ---------------------------------------------------------------

const ROW_HEIGHT = 28;
const HEADING_HEIGHT = 34;
const CALENDAR_HEIGHT = 162;
const LARGE_HEIGHT = 300;
const COLUMN_WIDTH = Math.floor((Device.screenSize().width * 0.84 - 40) / 2);

function addLine(stack, text, { size = 14, color = WHITE, bold = false } = {}) {
  const line = stack.addText(text);
  line.font = bold ? Font.semiboldSystemFont(size) : Font.systemFont(size);
  line.textColor = color;
  line.lineLimit = 1;
  line.minimumScaleFactor = 0.8;
  return line;
}

function addSymbol(stack, name, size, color) {
  const image = stack.addImage(SFSymbol.named(name).image);
  image.imageSize = new Size(size, size);
  image.tintColor = color;
}

/// A section's name, and how many of its to-dos did not fit.
function addHeading(widget, text, hidden) {
  const row = widget.addStack();
  row.size = new Size(0, HEADING_HEIGHT - 8);
  row.spacing = 6;
  row.centerAlignContent();
  addLine(row, text, { size: 17, bold: true });
  if (hidden > 0) addLine(row, `+${hidden} more`, { size: 12, color: GREY });
  return row;
}

function addStreak(row, streak) {
  row.addSpacer();
  const box = row.addStack();
  box.backgroundColor = BURGUNDY;
  box.cornerRadius = 6;
  box.setPadding(2, 8, 2, 8);
  addLine(box, `${streak}`, { bold: true });
  addSymbol(row, "bolt.fill", 15, ROSE);
}

function addTodo(column, todo, number, height) {
  const row = column.addStack();
  row.size = new Size(COLUMN_WIDTH, height);
  row.spacing = 6;
  row.centerAlignContent();
  addSymbol(row, `${number}.circle`, 20, ROSE);
  addLine(row, todo.text, { bold: todo.id === "main" });
  row.addSpacer();
  // Summaries from before the ticks have no ids.
  if (todo.id) row.setAction(`Done: ${todo.text}`, { id: `tick:${todo.id}` });
}

/// Two columns of numbered to-dos: 1-2-3 down, or 1-2 across.
function addTodos(widget, todos, rows, { across = false } = {}) {
  const numbered = todos
    .slice(0, rows * 2)
    .map((todo, i) => ({ todo, number: i + 1 }));
  const isLeft = ({ number }) => (across ? number % 2 === 1 : number <= rows);
  const columns = widget.addStack();
  columns.spacing = 12;
  for (const side of [
    numbered.filter(isLeft),
    numbered.filter((item) => !isLeft(item)),
  ]) {
    const column = columns.addStack();
    column.layoutVertically();
    for (const { todo, number } of side) addTodo(column, todo, number, ROW_HEIGHT);
  }
}

function addArrow(row, name, day) {
  const arrow = row.addStack();
  arrow.size = new Size(28, 100);
  arrow.centerAlignContent();
  const isPossible = day >= 0 && day <= DAYS_AHEAD;
  addSymbol(arrow, name, 16, isPossible ? ROSE : BURGUNDY);
  arrow.setAction(name === "chevron.left" ? "Day before" : "Next day", {
    id: `day:${Math.min(DAYS_AHEAD, Math.max(0, day))}`,
  });
}

async function addCalendar(widget, summary) {
  const day = shownDay();
  const date = dayFromNow(day);
  const events = await eventsOn(summary, day);
  const shown = events.slice(0, events.length > 3 ? 2 : 3);
  addHeading(widget, "Calendar", 0);

  const row = widget.addStack();
  row.centerAlignContent();
  addArrow(row, "chevron.left", day - 1);
  const box = row.addStack();
  box.layoutVertically();
  box.size = new Size(COLUMN_WIDTH * 2 + 12 - 56, 120);
  box.setPadding(8, 12, 8, 12);
  box.spacing = 3;
  box.cornerRadius = 12;
  box.borderWidth = 1;
  box.borderColor = BURGUNDY;

  const numbers = date.toLocaleDateString("en-GB", {
    day: "2-digit",
    month: "2-digit",
    year: "2-digit",
  });
  const name = ["Today – ", "Tomorrow – "][day] ?? "";
  addLine(box, name + numbers, { bold: true });
  addLine(box, date.toLocaleDateString("en-GB", { weekday: "long" }), {
    size: 12,
    color: GREY,
  });
  for (const { time, title } of shown) {
    const line = box.addStack();
    line.spacing = 6;
    if (time) addLine(line, time, { size: 13, color: ROSE });
    addLine(line, title, { size: 13 });
  }
  if (events.length > shown.length) {
    addLine(box, `+${events.length - shown.length} more`, { size: 12, color: GREY });
  }
  if (!events.length) addLine(box, "Nothing planned", { size: 13, color: GREY });
  box.addSpacer();
  addArrow(row, "chevron.right", day + 1);
}

/// Small and medium: one list, with the extra to-dos after the main task.
function addShort(widget, summary, { today, extras }, size) {
  const mains = today.filter((todo) => todo.id === "main");
  const others = today.filter((todo) => todo.id !== "main");
  const todos = [...mains, ...extras, ...others];
  const count = size === "small" ? 4 : 6;
  addStreak(addHeading(widget, "Today", 0), summary.streak);
  widget.addSpacer(4);
  if (!todos.length) addLine(widget, "All done for today", { color: GREY });
  if (size === "small") {
    const column = widget.addStack();
    column.layoutVertically();
    todos.slice(0, count).forEach((todo, i) => addTodo(column, todo, i + 1, 24));
  } else {
    addTodos(widget, todos, 3);
  }
  widget.addSpacer();
}

/// Large and full page: today, the extra ones, and the calendar if it fits.
async function addLong(widget, summary, { today, extras }, size) {
  const rowsFor = (todos, max) => Math.min(max, Math.ceil(todos.length / 2));
  const todayRows = today.length ? Math.max(3, rowsFor(today, 5)) : 1;
  const extraRows = rowsFor(extras, 3);
  const height =
    HEADING_HEIGHT +
    todayRows * ROW_HEIGHT +
    (extraRows && HEADING_HEIGHT + extraRows * ROW_HEIGHT);

  addStreak(
    addHeading(widget, "Today", today.length - todayRows * 2),
    summary.streak,
  );
  widget.addSpacer(8);
  if (today.length) addTodos(widget, today, todayRows);
  else addLine(widget, "All done for today", { color: GREY });
  widget.addSpacer();
  if (extraRows) {
    addHeading(widget, "Extra", extras.length - extraRows * 2);
    widget.addSpacer(8);
    addTodos(widget, extras, extraRows, { across: true });
    widget.addSpacer();
  }
  if (size !== "large" || height + CALENDAR_HEIGHT <= LARGE_HEIGHT) {
    await addCalendar(widget, summary);
  }
}

async function build(summary, size) {
  const widget = new ListWidget();
  widget.backgroundColor = new Color("#000000");
  widget.setPadding(14, 14, 14, 14);
  widget.url = SITE;
  widget.refreshAfterDate = new Date(Date.now() + REFRESH_MINUTES * 60000);
  if (!summary) {
    addLine(widget, "Sri OS", { bold: true });
    widget.addSpacer(6);
    addLine(widget, "Nothing to show.", { size: 12, color: GREY });
    addLine(widget, "Check Settings.", { size: 12, color: GREY });
    return widget;
  }
  const todos = openTodos(summary);
  const isShort = size === "small" || size === "medium";
  await (isShort ? addShort : addLong)(widget, summary, todos, size);
  return widget;
}

// --- Taps -----------------------------------------------------------------

/// `tick:` and the id of a to-do, or `day:` and the day for the calendar.
function handleTap(id) {
  const value = id.slice(id.indexOf(":") + 1);
  if (id.startsWith("day:")) {
    changeState({ day: Number(value), dayUntil: Date.now() + 5 * 60000 });
    return;
  }
  const tick = { todo: value, date: dateKey(new Date()) };
  changeState({ ticks: [...loadState().ticks, tick] });
}

if (args.widgetAction) handleTap(args.widgetAction.id);
await sendTicks();
const summary = await loadSummary();
// A tap should show its result at once.
if (summary && !args.widgetAction) await syncCalendar(summary);
const widget = await build(summary, config.widgetFamily ?? "large");
Script.setWidget(widget);
if (!config.runsInWidget) await widget.presentLarge();
Script.complete();
