# Architecture

How the Nazar code is organised. Product decisions live in [BUILD_PLAN.md](BUILD_PLAN.md); rules in
[../CLAUDE.md](../CLAUDE.md).

## Folder layout

```
lib/
  main.dart                     Entry point: loads stores and runs NazarApp
  app.dart                      NazarApp: CupertinoApp, theme mode, scopes, ThemeReveal
  core/
    theme/                      Design tokens: colours, text styles, spacing, radii, glass, CupertinoThemeData
    format/                     Formatting helpers (rupees, dates)
  data/
    models/                     Immutable domain models: Transaction, Category
    db/                         Drift (SQLite) database: payments table, migrations (database.g.dart is generated)
    repositories/               TransactionRepository: Drift implementation (app) + in-memory (tests), sample data
    transaction_store.dart      ChangeNotifier the UI talks to; wraps a repository
    app_scope.dart              InheritedNotifier that exposes the store to the widget tree
    settings_store.dart         SettingsStore (theme mode, budget; SharedPreferences) + SettingsScope
  shell/
    app_shell.dart              4 tabs in an IndexedStack (own navigators), fade-through on switch
    glass_tab_bar.dart          Floating liquid-glass tab bar with centre + for Quick add (same on Android and iOS)
  features/
    home/                       Dashboard: greeting + live logo (no title), month total, ring, week chart, latest
    activity/                   Transactions list (filters, swipe, context menu) + transaction detail
    insights/                   Reports (Week / Month / Year by category, vs previous period)
    quick_add/                  Quick add sheet + rule-based phrase parser
    review/                     Card-by-card review of payments that need a category check
    export/                     Export report model + Excel/PDF builders + share (Settings → Export)
    intro/                      Animated logo played once at launch
    settings/                   Appearance, budget, about
  widgets/                      Shared widgets: rows, tiles, Pressable, AnimatedRupees, FadeSlideIn,
                                toast, NazarEye (live logo), ThemeReveal
branding/                       Logo SVGs, HTML sources and rendered cover/poster/store graphics
tool/                           Scripts (make_icons.sh)
test/                           Mirrors lib/
docs/                           Build plan, architecture
```

## Data flow

```
nazar.sqlite (on device)  ⇄  DriftTransactionRepository  ⇄  TransactionStore (ChangeNotifier)  ⇄  AppScope  ⇄  Screens
```

- Screens call `AppScope.of(context)` to get the `TransactionStore`, read derived data from it
  (month total, grouped by day, totals by category) and call its methods to change data.
- The store notifies listeners after every change; `AppScope` is an `InheritedNotifier`, so dependent widgets
  rebuild automatically.
- The store keeps all payments in memory (newest first) and writes every change through to SQLite, so
  screens stay synchronous and fast while data survives restarts.
- Schema changes: edit `lib/data/db/database.dart`, bump `schemaVersion`, add a migration step, then run
  `dart run build_runner build --delete-conflicting-outputs` and commit the regenerated `database.g.dart`.

## Packages

| Package | Why |
| --- | --- |
| cupertino_icons | iOS icon set |
| shared_preferences | Small on-device key-value storage for settings (theme, budget) |
| excel | Builds .xlsx exports on device |
| pdf | Builds PDF exports on device (with bundled Noto Sans for the ₹ glyph) |
| share_plus | System share sheet to save or send an export |
| path_provider | Temporary folder for export files |
| drift, drift_flutter (+ drift_dev, build_runner) | On-device SQLite database for payments |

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
  - [x] Branding: logo, icons, splash, cover, poster, store graphics
  - [x] Appearance setting (System / Light / Dark) with persisted settings
  - [x] Interaction pass: week chart, review flow, undo toasts, context menu, hero, motion
  - [x] Animated launch logo
  - [x] Export to Excel / PDF (24 h, 7 days, month, 6 months, year)
  - [x] Local database (Drift / SQLite)
  - [x] Nazar text style (Poppins) with a System option
- [ ] 2. SMS on Android
- [ ] 3. AI layer
- [ ] 4. Insights
- [ ] 5. iPhone path and polish
- [ ] Future: monthly report saved automatically (see build plan)
