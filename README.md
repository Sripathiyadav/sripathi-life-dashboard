# ⚡ Sri OS

A personal life dashboard, built with Flutter for the web and made for the
phone. It turns the day into habits with XP, streaks and levels, and keeps
projects, exams, goals, plans, jobs, money and content in one place.

| Page | What it does |
|---|---|
| ⚡ Today | The money spent and left this month, the kind of day, and a graph that connects your items to 2027 in the centre. Below it the to-dos: your main task, the habits of a work, free or exam day, and your own, which come back every day. Extra to-dos stay until you tick them off or delete them. What is late and what comes up next, "What if" questions, a line for the journal and the star. |
| 🗓️ Calendar | A whole month, and next to it one list of every plan, exam, interview and deadline that comes up. Tap a day to add a plan, or to mark it as a work day. Counts your work days of the year against the 140 a student visa allows. |
| 🎯 Goals | Goals for 2027. One that belongs to a habit counts itself. |
| 📦 Projects | Progress, status, deadline and next action |
| 📚 Exams | Study hours, and how many a day are still needed |
| 💼 Jobs | Companies, status of each application, and interview prep |
| 🏛️ Uni | Programs with deadline, requirements, link and the uni-assist status |
| 💶 Money | What you spent, earned and have left each month, where and when. Bills you paid for a group, and who still owes you. Loan, rent and income. |
| 🏆 Habits | All habits and the level map |
| 📱 Content | From idea to posted. Some ideas come with finished carousel slides. |
| 🌙 Weekly review | One question at a time, with the week's numbers filled in |
| ✏️ Journal | A few lines about each day, with a search through the earlier ones |
| ⚙️ Settings | Light or dark, sync, the iPhone widget, backup, restore, daily reminder and reset |

## Run it

```bash
flutter run -d web-server --web-port 5173
```

Open http://localhost:5173 in your own browser. Always use the same port, since
the browser keeps your progress per address.

Check your changes before you save them to git:

```bash
flutter analyze && flutter test
```

## Where things are

The folders are the ones from Sprichst. Inside `features/`, every page follows
MVVM.

```
lib/
├── app/        start, routes, theme, and AppController (holds and saves the data)
├── domain/     what the app is about, without any screen
│   ├── catalogue/     your lists: habits, projects, exams, content ideas...
│   ├── models/        what a habit, a goal, a plan... is
│   ├── rules/         your rules: XP, streak, late, goals, money...
│   └── repositories/  what the storage must be able to do
├── data/       the browser (storage, backup file, notifications) and sync
├── features/   one folder per page: *_view.dart and *_view_model.dart
└── shared/     widgets that several pages use
```

### The look

Every page is made of the same few parts, in `shared/widgets/`. Use them for
anything new, so that everything keeps matching:

- `AppPage` has the title and `PageColumns`, which puts cards side by side on the
  laptop and below each other on the phone.
- `AppCard` is a box. With `onAdd` it gets the round plus at the bottom right,
  the one way to add something.
- `ListRow`, `ProgressLine` and `AppTable` fill a card, `StatsCard` shows numbers.
- A tap opens the details with `openSheet`.

Spaces are 5, 8, 13, 21, 34 or 55 (`AppSpace`): each is about 1.618 times the one
before it, the golden ratio. Text is 13, 16, 21 or 34 (`AppText`).
Burgundy is only for what is chosen or done, for progress, and for the main
button. `AppColors` has every colour twice, for light and for dark.
Cards, the plus and sheets have a soft shadow each (`AppShadow`).
In dark mode the background is a dark grey, not black, so that the shadows show.

### How a tap travels (MVVM)

1. **View**, `today_view.dart`: draws the page. A tap calls the view model.
2. **ViewModel**, `today_view_model.dart`: decides what the tap means and
   prepares what the page shows. It knows no widgets.
3. **Model**, `domain/`: `toggleHabit` in `day_rules.dart` works out the new XP.
4. `AppController` keeps the result and saves it. Every page updates by itself.

## Change your rules

All paths are inside `lib/`.

| I want to change | Open |
|---|---|
| Habits and their XP | `domain/catalogue/habits.dart` |
| Levels and badges | `domain/catalogue/levels.dart` |
| Projects and deadlines | `domain/catalogue/projects.dart` |
| Exams | `domain/catalogue/exams.dart` |
| Goal ideas, and the habit that counts them | `domain/catalogue/goal_ideas.dart` |
| Weekly targets, and the habits that fill them in | `domain/catalogue/weekly_review_options.dart` |
| What ticking a habit or picking a mode does | `domain/rules/day_rules.dart` |
| Streak, freeze days and skip passes | `domain/rules/streak_rules.dart` |
| Content ideas and their slides | `domain/catalogue/content_plan.dart` |
| Kinds of income and spending | `domain/catalogue/money_categories.dart` |
| What the graph connects | `domain/rules/connection_rules.dart` and `domain/catalogue/connections.dart`, also the name in the centre |
| Order of the cards on Today | `features/today/today_view.dart` |
| Work days: the limit, and the month the year starts | `domain/rules/work_day_rules.dart` |
| Interview prep | `domain/catalogue/interview_prep.dart` |
| When the daily reminder comes | `domain/rules/reminder_rules.dart` |
| When a project is stale or urgent | `domain/rules/project_rules.dart` |
| What counts as late | `domain/rules/late_rules.dart` |
| When a goal counts itself | `domain/rules/goal_rules.dart` |
| The questions of the Sunday review | `ReviewQuestion` in `features/weekly/weekly_view_model.dart` |
| Links to Notion | `domain/catalogue/notion_links.dart` |
| Colours and text sizes | `app/theme/`, light and dark next to each other. A brighter red is only for what is late |
| The questions that help to start in the journal | `features/journal/journal_view.dart` |
| Icons of money kinds | `shared/widgets/item_icons.dart` |

Never change the `id` of a habit, project or exam: your progress is saved under
it. To take a project off the board, set `isRetired: true` instead of deleting
it; its notes stay readable below the board. After adding a new emoji, run `tool/emoji_font.sh`.

A new page needs a view and a view model in `features/`, and one line in
`app/app_router.dart`.

## The streak

- Ticking a habit, the main task or an extra to-do, or picking a mode, counts the day.
- A missed day uses one of the 2 freeze days of the month, then a skip pass.
  Seven active days earn a pass.
- Without either, a missed day takes 1 off the streak. It never goes back to 0.

## Your progress

Everything is saved in the browser first, so the app also works without
internet. After you sign in with Google under Settings, it is also kept in your
Firebase account and shared with your other devices. Export a backup every
Sunday under Settings.

This repository is public. Amounts, people, universities and companies are typed in the
app and never belong in the code. A backup file has them all, so keep it out of
this folder.

A file with `"adds": true` at the top and items for a list, such as `unis`, only
adds them when you import it under Settings. Items you already have are left out.

The app reads the storage and the backup files of the old React version. On an
address where that version ran, it finds your progress by itself. On a new
address, import a backup.

## Sync

- **What is shared:** everything except the daily reminder and the choice of light
  or dark, which every device has for itself, and the events of the iPhone,
  which every device gets separately.
- **How:** the saved data is cut into small records, such as one plan or one
  day. For each one the app remembers what the device and the account had in
  common last, so it knows who changed what.
- **Changed on two devices at once:** XP adds up, an edit beats a deletion, and
  otherwise the newer change wins. One thing to know: the same habit ticked on
  two devices that are both offline counts its XP twice.
- **Where:** `data/sync/`. The rules for joining are in `json_merge.dart`.
- **A new list of items** only needs a line in `data/local/saved_sections.dart`.
- **Who can open it:** only your Google account, see `firestore.rules`.
- **Signing in:** once on every device. Safari and the Home Screen icon on the
  iPhone count as two. While a device isn't syncing, Today says so. The live
  site serves Google's sign-in pages under its own address (`web/_redirects`),
  which the Google login of the Firebase project has to allow:
  `https://sripathi-os.netlify.app/__/auth/handler`.

To try sync without the real project, start the Firebase emulators (they need
Java) with the rules open to `demo@example.com`, and run the app with
`--dart-define=FIREBASE_EMULATOR=localhost`:

```bash
firebase emulators:start --project life-os-d30c0 --only auth,firestore
```

## The iPhone widget and calendar

It runs in the free app Scriptable, with the script in `assets/phone_widget/`.
Set it up under Settings, which copies the script with its secret key.

- **What it shows:** `domain/rules/phone_widget_rules.dart` picks it. The
  widget lists the open to-dos: the main task, the habits, your own
  daily ones and the extra ones.
  The large and the full-page size also show the calendar, with the events of
  the iPhone's own calendar. Money, jobs and universities stay out.
- **How it gets there:** the app saves that summary in Firebase whenever it has
  synced. The widget can't sign in, so it reads the summary by its key. It can
  read nothing else of yours.
- **A tap on a to-do** ticks it off. The widget leaves a note next to the
  summary, and the app takes it from there the next time it is open on any
  device. That needs iOS 17 and a current Scriptable.
- **Apple Calendar:** the script copies your plans and open exams into a
  calendar called Sri OS, which you make once in the Calendar app. Each copy has
  its plan's id in the notes. What you change or delete there goes back to the
  app, except one day of a repeating plan, which then only differs on the
  iPhone. A plan counts as deleted once it is gone for 10 minutes, and an
  emptied or missing calendar never deletes anything.
- **Your other iPhone events** go the other way: the script leaves those from
  7 days ago to 90 days ahead next to the summary, where only your account can
  read them. They show up in Calendar and are changed on the iPhone.
- **How fresh it is:** iOS decides when a widget reloads, usually every 15
  minutes or later.
- **On the Mac:** turn on iPhone Widgets in System Settings, then add it to the
  desktop with Edit Widgets.

After a change of the script, copy it to Scriptable again.

## The old React version

It is in the git history, under the tag `react-version`. To look at it:

```bash
git checkout react-version
```

To put the website online, see [DEPLOY.md](DEPLOY.md).
