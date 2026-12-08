# MedTime (Flutter)

Flutter port of the MedTime mobile HTML prototype.

## Run
```bash
flutter create . --platforms=android,ios   # generates android/ ios/ folders (keeps lib/ and pubspec.yaml)
flutter pub get
flutter run
```

## Structure
```
lib/
  main.dart                 app entry + MaterialApp.router
  router/app_router.dart    go_router: splash + ShellRoute (bottom nav)
  theme/                    colors, text styles, icons, ThemeData
  models/                   Medicine, DoseLog + sample data
  widgets/                  reusable UI (cards, hero, buttons, form fields…)
  screens/                  splash, home, medicines, details, add, history, profile, settings
```

## HTML → Flutter mapping
| HTML / CSS            | Flutter                              |
|-----------------------|--------------------------------------|
| `styles.css` :root    | `AppColors`, `AppText`, `AppTheme`   |
| `.card`, `.med-row`   | `AppCard`, `MedRow`                  |
| `.hero`               | `HeroCard`                           |
| `.bottom-nav`         | `MainShell` (ShellRoute)             |
| `.fab`                | `AddMedicineFab`                     |
| `.choice` + app.js    | `ChoiceGroup` (stateful)             |
| Lucide icons          | `AppIcons` (Material equivalents)    |
| page links            | `go_router` (`context.go/push/pop`)  |
