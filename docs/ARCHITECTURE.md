# Architecture

How the Nazar code is organised. Product decisions live in [BUILD_PLAN.md](BUILD_PLAN.md); rules in
[../CLAUDE.md](../CLAUDE.md).

## Folder layout

```
lib/
  main.dart                     Entry point: builds the store and runs NazarApp
  app.dart                      NazarApp: CupertinoApp, theme, AppScope
  core/
    theme/                      Design tokens: colours, text styles, spacing, radii, CupertinoThemeData
    format/                     Formatting helpers (rupees, dates)
  data/
    models/                     Immutable domain models: Transaction, Category
    repositories/               Storage interfaces + implementations (in-memory now, Drift later)
    transaction_store.dart      ChangeNotifier the UI talks to; wraps a repository
    app_scope.dart              InheritedNotifier that exposes the store to the widget tree
  shell/
    app_shell.dart              CupertinoTabScaffold with the 4 tabs
  features/
    home/                       Dashboard (month total, budget ring, latest payments)
    activity/                   Transactions list + transaction detail
    insights/                   Reports (Week / Month / Year by category)
    quick_add/                  Quick add sheet + rule-based phrase parser
    settings/                   Settings
  widgets/                      Widgets shared by 2+ features
test/                           Mirrors lib/
docs/                           Build plan, architecture
```

## Data flow

```
Repository (in-memory → Drift)  ⇄  TransactionStore (ChangeNotifier)  ⇄  AppScope  ⇄  Screens
```

- Screens call `AppScope.of(context)` to get the `TransactionStore`, read derived data from it
  (month total, grouped by day, totals by category) and call its methods to change data.
- The store notifies listeners after every change; `AppScope` is an `InheritedNotifier`, so dependent widgets
  rebuild automatically.
- Swapping the in-memory repository for Drift (SQLite) only touches `lib/data/repositories/` and `main.dart`.

## Packages

| Package | Why |
| --- | --- |
| cupertino_icons | iOS icon set |

No state-management package: `ChangeNotifier` + `InheritedNotifier` is enough at this size.

## Status

Build order from the plan:

- [ ] 1. Core without AI
  - [x] Design system (tokens, theme, dark mode)
  - [x] Tab shell
  - [x] Home dashboard
  - [x] Transaction list + detail (search, filter, swipe actions)
  - [x] Manual add (Quick add sheet, rule-based parser)
  - [x] Basic Insights report and Settings (budget)
  - [ ] Local database (Drift); budget persistence
  - [ ] Inter font on Android
- [ ] 2. SMS on Android
- [ ] 3. AI layer
- [ ] 4. Insights
- [ ] 5. iPhone path and polish
