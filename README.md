# Peachy 🍑

A soft & cute weight-gain food tracker and home leg/glute workout log, built with Flutter Web so it installs on an iPhone as a home-screen app (no Mac needed).

## What it does

- **Today**: calorie ring and what's left for protein, carbs and fat. Shows a banner if you haven't eaten in 4h+, and a celebration when you hit your calorie goal.
- **Add food**: type it in, or paste Claude's estimate (`name | grams | kcal | protein | carbs | fat`).
- **Workout**: session A/B plan with a checkbox and reps field for every set, plus last time's reps.
- **Progress**: weight log with a 7-day-average chart.
- **History**: past days with totals and your daily note.
- Dark mode, and everything is stored locally on the device (Hive / IndexedDB).

Full brief: [`docs/peachy-brief.pdf`](docs/peachy-brief.pdf)

## Run it (VS Code)

```bash
# 1. one time: generate the web platform files Flutter needs (won't touch lib/)
flutter create . --platforms web --project-name peachy

# 2. get packages
flutter pub get

# 3. run in Chrome
flutter run -d chrome
```

Run the tests with `flutter test`.

## Put it on your iPhone

```bash
flutter build web --release
```

Deploy `build/web` to any static host (Firebase Hosting, Vercel, Netlify, GitHub Pages), open the URL in Safari, then **Share → Add to Home Screen**.

## Structure

```
lib/
  main.dart, app.dart           app shell + bottom bar
  core/                         theme, storage, formatting, shared widgets
  features/
    food/                       entries, Claude paste parser, Today screen, add sheet, celebration
    history/                    past days
    workout/                    A/B plan, set logs, workout screen
    progress/                   weight log + chart
    settings/                   targets, dark mode, Claude prompt
```

State: Cubit (`flutter_bloc`) · Storage: `hive_ce` · Font: Nunito (`google_fonts`)

Visual style inspired by the Sandow fitness UI kit on Dribbble.
