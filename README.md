# ⚡ Sri OS

A personal life dashboard, built with Flutter for the web and made for the
phone. It turns the day into habits with XP, streaks and levels, and keeps
projects, exams, goals, plans, jobs, money and content in one place.

| Page | What it does |
|---|---|
| ⚡ Today | One main task on top, the countdown to the next exam, and the habits of a work, free or exam day. The "Late" card gathers what is overdue, and "What if" parks your questions as a tree. |
| 🗓️ Week | A tile for each day with its plans, exams, interviews and deadlines. Tap a day for the details. |
| 🎯 Goals | Goals for 2027. One that belongs to a habit counts itself. |
| 📦 Projects | Progress, status, deadline and next action |
| 📚 Exams | Study hours, and how many a day are still needed |
| 💼 Jobs | Companies, status of each application, and interview prep |
| 🏛️ Uni | Universities, deadlines and the uni-assist status |
| 💶 Money | Loan, rent, income, and where the money went |
| 🏆 Habits | All habits and the level map |
| 📱 Content | From idea to posted. Some ideas come with finished carousel slides. |
| 🌙 Weekly review | One question at a time, with the week's numbers filled in |
| ⚙️ Settings | Backup, restore, daily reminder and reset |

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
| Interview prep | `domain/catalogue/interview_prep.dart` |
| When the daily reminder comes | `domain/rules/reminder_rules.dart` |
| When a project is stale or urgent | `domain/rules/project_rules.dart` |
| What counts as late | `domain/rules/late_rules.dart` |
| When a goal counts itself | `domain/rules/goal_rules.dart` |
| The questions of the Sunday review | `ReviewQuestion` in `features/weekly/weekly_view_model.dart` |
| Links to Notion | `domain/catalogue/notion_links.dart` |
| Colours and text sizes | `app/theme/` |
| The forest behind the pages | `assets/images/forest.jpg` (drawn by `tool/forest.py`) |

Never change the `id` of a habit, project or exam: your progress is saved under
it. To take a project off the board, set `isRetired: true` instead of deleting
it; its notes stay readable below the board. After adding a new emoji, run `tool/emoji_font.sh`.

A new page needs a view and a view model in `features/`, and one line in
`app/app_router.dart`.

## The streak

- Ticking a habit or the main task, or picking a mode, counts the day.
- A missed day uses one of the 2 freeze days of the month, then a skip pass.
  Seven active days earn a pass.
- Without either, a missed day takes 1 off the streak. It never goes back to 0.

## Your progress

Everything is saved in the browser first, so the app also works without
internet. After you sign in with Google under Settings, it is also kept in your
Firebase account and shared with your other devices. Export a backup every
Sunday under Settings.

This repository is public. Amounts, universities and companies are typed in the
app and never belong in the code. A backup file has them all, so keep it out of
this folder.

The app reads the storage and the backup files of the old React version. On an
address where that version ran, it finds your progress by itself. On a new
address, import a backup.

## Sync

- **What is shared:** everything except the daily reminder, which every device
  has for itself.
- **How:** the saved data is cut into small records, such as one plan or one
  day. For each one the app remembers what the device and the account had in
  common last, so it knows who changed what.
- **Changed on two devices at once:** XP adds up, an edit beats a deletion, and
  otherwise the newer change wins. One thing to know: the same habit ticked on
  two devices that are both offline counts its XP twice.
- **Where:** `data/sync/`. The rules for joining are in `json_merge.dart`.
- **A new list of items** only needs a line in `data/local/saved_sections.dart`.
- **Who can open it:** only your Google account, see `firestore.rules`.

To try sync without the real project, start the Firebase emulators (they need
Java) with the rules open to `demo@example.com`, and run the app with
`--dart-define=FIREBASE_EMULATOR=localhost`:

```bash
firebase emulators:start --project demo-sri-os --only auth,firestore
```

## The old React version

It is in the git history, under the tag `react-version`. To look at it:

```bash
git checkout react-version
```

To put the website online, see [DEPLOY.md](DEPLOY.md).
