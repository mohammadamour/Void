# Void Architecture & Functionality

Void is a productivity ecosystem designed for the **Nothing Phone (2a)**, prioritizing high-contrast aesthetics, OLED optimization, and intentional focus.

---

## 🌌 Overview
Void adheres to a strict **Minimalist Design Philosophy**. The interface utilizes a pure black background (`0xFF000000`) to leverage OLED hardware, reducing power consumption and creating a seamless "ink" effect. Interactions are tactile, utilizing subtle haptics and high-fidelity animations.

---

## 🗓️ Weekly Objectives
The Weekly View focuses on long-arc goals using a high-leverage constraint system.

- **1-2-4 Priority Weighting**: Enforces essentialism by limiting the week to a maximum of **1 Critical**, **2 Essential**, and **4 Important** objectives.
- **Dynamic Sorting**: Objectives are automatically ordered by importance (Critical > Essential > Important).
- **Completion Sink**: To maintain focus on active work, completed objectives automatically sink to the bottom of the list, regardless of their priority.
- **State Management**: Orchestrated via **Riverpod** for reactive UI updates and reliable state serialization.

---

## 📥 Daily View
The Daily View is the operational hub for immediate tasks.

- **Priority Stripes**: Tasks are visually categorized by vertical colored stripes reflecting their urgency.
- **Visual Feedback**: Once a task or all its sub-tasks are completed, the UI applies a **Green Hue** and reduces the card's opacity, providing a clear sensory signal of progress.
- **Progressive Disclosure**: Detailed task information and sub-tasks are accessible via tap, keeping the main feed clean.

---

## ⏲️ Focus Timer (Void Mode)
A deep-work engine designed to eliminate digital friction.

- **Custom Input**: Users can define exact session lengths down to the second (H:M:S) via a custom duration picker.
- **The Ring UI**: Progress is visualized through a minimalist circular ring that progressively disappears as time elapses, drawn with high efficiency.
- **Void Mode**: A full-screen, distraction-free environment triggered manually.
  - **Ghost Interactions**: Numbers are hidden by default. A **single-tap** reveals the countdown temporarily, while a **double-tap** exits the mode.
  - **Auto-Fade**: Revealed numbers automatically dim after a few seconds of inactivity to restore total focus.

---

## 🛠️ Technical Implementation
- **CustomPainter**: Utilized for the Focus Timer ring to ensure smooth, performant rendering without overhead.
- **OLED Protection**: Implementation of **Pixel Shifting** logic in full-screen modes to prevent hardware burn-in by periodically offsetting UI elements.
- **Persistence**: Powered by **Isar** for a robust, high-performance local data layer.
- **Persistence Logic**: Screen stay-on logic is handled via **Wakelock** during active focus sessions.

---

## Recent Project Additions & Updates
This section summarizes features and code-level changes added during recent development, including the Habit Tracker implementation and weekly module restoration.

- **Habit Tracker (new)**
  - Data model: `GlobalSettings`, `Habit`, and `HabitLog` collections in Isar (see `lib/features/habit/habit_model.dart`).
  - Persistence: Isar is used as the local database. Schema code is generated into `habit_model.g.dart` and registered via the Isar provider at startup (`lib/core/storage/isar_provider.dart`).
  - UI components:
    - `HabitView` (`lib/features/habit/habit_view.dart`) — main screen that shows period setup (first-launch) and the habit tracker dashboard.
    - `HabitOverviewCard` — period progress, day index, and quick stats.
    - `HabitCard` — per-habit card showing icon, type, frequency, a compact heatmap, and check-in actions.
    - `CreateHabitForm` (`lib/features/habit/create_habit_form.dart`) — bottom-sheet form to create habits (emoji, color, type, target, frequency, note mode).
    - `HabitHeatmap` (`lib/features/habit/habit_heatmap.dart`) — horizontal grid of day squares showing logged/missed/future state. Squares are selectable; the selected date is used when logging retroactive entries.
  - Behavior:
    - Heatmap squares are tappable to select a date within the active challenge period.
    - `CHECK IN` / `LOG` actions log to Isar using the selected heatmap date (not just "today"), enabling retroactive logging.
    - Binary and incremental habits are supported; incremental habits record partial completions using `completedIncrements` and `targetIncrements`.

- **Weekly module recovery**
  - The `weekly_model.dart`, `weekly_provider.dart`, and associated views were restored after accidental changes. The provider persists short-lived state and computes progress for the navigation bar.

- **Infrastructure & fixes**
  - Isar integration: fixed schema registration to explicitly include `GlobalSettingsSchema`, `HabitSchema`, and `HabitLogSchema` at open time.
  - Enum serialization: `@Enumerated(EnumType.ordinal)` is used for enums (matching the installed Isar version) to avoid generation/runtime issues.
  - Query usage: date-range queries updated to use `includeLower`/`includeUpper` parameters as generated by Isar's query API.
  - UI API compatibility fixes: replaced deprecated/invalid API calls (for example `ElevatedButton.from`) with current Flutter APIs (`ElevatedButton.styleFrom`).

## Architecture Notes

- **State management**
  - Riverpod for all feature state, with `StateNotifier`/`StateNotifierProvider` and a mixture of `StreamProvider`/`StreamProvider.family` for Isar watch streams.

- **Storage**
  - Isar: primary structured data store for habits, logs, and other models. Generated code lives alongside models (e.g. `lib/features/habit/habit_model.g.dart`).
  - SharedPreferences: short, simple preferences persisted via `shared_prefs_provider` in `lib/core/storage/storage_providers.dart`.

- **Navigation**
  - `NavigationShell` (`lib/features/navigation/navigation_shell.dart`) maps `VoidTab` values to feature views (Todo, Weekly, Focus, Habits, Vision, Timeline, Stats, Notes, Docs, Settings). The Habit tab renders `HabitView`.

## Developer Workflow

- Regenerate Isar generated code after schema changes:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

- Run analyzer and fix lints regularly:

```bash
flutter analyze
```

- Run the app on device/emulator:

```bash
flutter pub get
flutter run
```

## Recent Known Issues & TODOs

- Habit UI polish: the initial implementation focuses on functionality (selection + logging); heatmap visuals and animations can be improved (color scale, legends, accessibility). File to edit: `lib/features/habit/habit_heatmap.dart`.
- Habit detail modal: add a detail view per habit to edit, view historical notes, and delete logs.
- Lints: several `prefer_const_constructors` and minor stylistic lints remain across views; these are informational but should be cleaned up gradually.
- Tests: unit and widget tests are limited; adding tests around Isar queries and provider behavior is recommended.

## Contact & Notes

- If you change any Isar `@collection` definitions, re-run the build_runner command above and restart the app.
- For UI iterations, prefer small, incremental visual changes and preview frequently on device to ensure the Nothing Phone OLED look remains consistent.

---

If you want, I can now: (1) produce a small visual patch to strengthen heatmap contrast and selected-state visuals, or (2) create the habit-detail modal with note entry and log deletion. Tell me which to do next.
