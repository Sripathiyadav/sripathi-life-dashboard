# ⚡ Sri OS in Flutter

The Flutter version of Sri OS. It does everything the React version does, plus a
"Late" card on Today, goals that count themselves, and a guided Sunday review.
The React version (`src/`, `package.json`) stays until this one replaces it.

## Run it

```bash
flutter run -d web-server --web-port 5180
```

Open http://localhost:5180 in your own browser. Always use the same port, since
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
│   ├── catalogue/     your lists: habits, levels, projects, exams, goal ideas
│   ├── models/        what a habit, a goal, a plan... is
│   ├── rules/         your rules: XP, streak, late, goals, review
│   └── repositories/  what the storage must be able to do
├── data/       how it is stored: the browser, and the backup file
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

| I want to change | Open |
|---|---|
| Habits and their XP | `domain/catalogue/habits.dart` |
| Levels and badges | `domain/catalogue/levels.dart` |
| Projects and deadlines | `domain/catalogue/projects.dart` |
| Exams | `domain/catalogue/exams.dart` |
| Goal ideas, and the habit that counts them | `domain/catalogue/goal_ideas.dart` |
| Weekly targets, and the habits that fill them in | `domain/catalogue/weekly_review_options.dart` |
| What ticking a habit or picking a mode does | `domain/rules/day_rules.dart` |
| Jokers and streak | `domain/rules/streak_rules.dart` |
| When a project is stale or urgent | `domain/rules/project_rules.dart` |
| What counts as late | `domain/rules/late_rules.dart` |
| When a goal counts itself | `domain/rules/goal_rules.dart` |
| The questions of the Sunday review | `ReviewQuestion` in `features/weekly/weekly_view_model.dart` |
| Colours and text sizes | `app/theme/` |

Never change the `id` of a habit, project or exam: your progress is saved under
it. After adding a new emoji, run `tool/emoji_font.sh`.

A new page needs a view and a view model in `features/`, and one line in
`app/app_router.dart`.

## Your progress

The app reads and writes the same browser storage and the same backup files as
the React version.

- On the same address (sripathi-os.netlify.app), it finds your progress itself.
- On another address, such as localhost, export a backup in the old app under
  Settings and import it in the new one.

Moving to Firebase later means one new class that implements
`AppDataRepository`, set in `main.dart`.
