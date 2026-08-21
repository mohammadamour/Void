# 🌌 Void

> A minimalist, high-contrast productivity ecosystem built for deep focus — designed for OLED displays with intentional, distraction-free workflows.

Void is a cross-platform Flutter productivity app that brings together daily task management, weekly goal-setting, habit tracking, and a focus timer — all wrapped in a pure-black, Nothing-inspired aesthetic that prioritizes clarity over clutter.

---

## 🎥 Demo



<div align="center">
  <video src="https://github.com/user-attachments/assets/1e23a8fa-830a-4e32-8992-b134bbc0e597" width="280" autoplay loop muted playsinline></video>
</div>

---

## ✨ Features

### 📥 Daily Inbox (Todo List)
- **1-2-4 Priority Scale**: Tasks use a weighted power-scale system — Critical (4pts), Important (2pts), Default (1pt)
- **Smart Constraints**: Enforces limits — max 1 Critical, max 3 Important, 7–10 total tasks per day to prevent overwhelm
- **Sub-Task System**: Break tasks into nested sub-steps; parent completion auto-updates when all sub-tasks are checked
- **Adaptive Sorting**: Critical → Important → Default, with completed tasks auto-sinking to the bottom
- **Weighted Progress Bar**: Animated linear progress indicator driven by priority-weighted points, not just task count
- **Productivity Velocity**: Real-time comparison of progress vs. time-elapsed in a standard 9–5 workday
- **Modal Entry**: FAB-triggered bottom-sheet for rapid-fire task entry with "stay-open" mode for batch adding

<div align="center">
<img src="Void%20Media/Daily%20Inbox.png" alt="Void Daily Inbox" width="320">
<img src="Void%20Media/Daily%20Inbox%20View.png" alt="Void task entry view" width="320">
</div>

### 🗓️ Weekly Objectives
- **5-Tier Priority System**: Critical (5), Essential (4), Important (3), Trivial (2), Optional (1) — with strict tier limits (1 Critical, 2 Essential, max 10 total)
- **Manual Week Start**: The 7-day countdown begins when you create your first objective (no fixed calendar lock-in)
- **Adaptive Status Engine**: Live labels — *CRUSHING IT*, *ON TRACK*, or *BEHIND* — based on a ±15% buffer vs. time-weighted progress
- **Countdown Clock**: Live 7-day timer; turns red when < 24h remain
- **Review Mode Lock**: When the week expires, the view blurs into read-only review until you manually start a fresh week
- **Overdrive Points**: Optional objectives contribute bonus progress without inflating the denominator (push past 100%)
- **Dual Progress Tracking**: Manual slider + sub-task-based effective progress, with a reality-sync floor so the slider never drops below sub-task completion
- **Glassmorphism Cards**: Black cards with 5% white tint, 2px left-side color accent, priority pills, and "Why this matters" field per objective

<div align="center">
<img src="Void%20Media/Weekly%20Objectives.png" alt="Void Weekly Objectives" width="320">
<img src="Void%20Media/Weekly%20Objective%20View.png" alt="Void weekly objective detail" width="320">
<!-- <img src="Void%20Media/asedf.png" alt="Void edit objective view" width="320"> -->
</div>

### ⏲️ Focus Timer (Void Mode)
- **Custom Duration Input**: Set exact sessions down to the second (H:M:S) or pick from presets
- **Minimalist Ring UI**: High-performance `CustomPainter` circular ring that progressively disappears as time elapses
- **State Persistence**: Timer state survives app restarts; auto-resumes if the app was killed while running
- **Periodic Save**: Snapshots every 10s to prevent progress loss
- **Void Mode**: Full-screen distraction-free view (tap for temp reveal, double-tap to exit)

<div align="center">
<img src="Void%20Media/Focus%20Timer.png" alt="Void Focus Timer" width="320">
</div>

### 🧭 Habit Tracker
- **Challenge Periods**: User-defined cycles (10–45 days) with fixed start/end dates
- **Dual Habit Types**:
  - **Binary**: Simple done / not done habits
  - **Incremental**: Target-based habits (e.g., "4 glasses of water") with custom increment labels
- **Per-Habit Configuration**: Theme color hex, custom icon/emoji, weekly frequency target, note mode (off / optional / required)
- **Habit Heatmap**: Period-wide grid visualization of completion
- **Retroactive Logging**: Tap any day in the heatmap to check in on past dates



<div align="center">
  <video src="https://github.com/user-attachments/assets/0822d07e-3ad9-4f0f-944e-2077151bab82" 
    width="280" autoplay loop muted playsinline></video>
</div>

<div align="center">
<img src="Void%20Media/Habit%20Tracker.png" alt="Void Habit Tracker" width="320">
<img src="Void%20Media/Habit%20View.png" alt="Void new habit view" width="320">
</div>

### 🧭 Navigation Shell
- **Drawer Navigation**: 10 tabs wired up — Daily Inbox, Weekly Objectives, Focus Timer, Habit Tracker, Yearly Vision, Timeline, Tracking & Stats, Notes, Documentation, Settings
- **Context-Aware AppBar**: Custom `VoidAppBar` with live progress bar that auto-switches metric based on active tab (Daily vs. Weekly)
- **OLED-Optimized System UI**: Transparent status bar, black nav bar, light icons across Android + Windows

---

<div align="center">
<img src="Void%20Media/Side%20Bar.png" alt="Void navigation sidebar" width="320">
</div>

## 🛠️ Tech Stack

| Layer | Technology | Purpose |
| :--- | :--- | :--- |
| **Framework** | Flutter 3.x (Dart ≥3.3.0) | Cross-platform UI (Android + Windows) |
| **State Management** | `flutter_riverpod` ^2.5.1 | Reactive state, providers, notifiers |
| **Local DB (Structured)** | `isar` ^3.0.5 + `isar_flutter_libs` | Habit collections, indexed queries |
| **Local Storage (KV)** | `shared_preferences` ^2.2.2 | Tasks, weekly state, focus timer persistence |
| **IDs** | `uuid` ^4.3.3 | UUID v4 identifiers for tasks, sub-tasks, objectives |
| **Notifications** | `flutter_local_notifications` ^17.0.0 | Local reminders (habit/task hooks ready) |
| **Path Resolution** | `path_provider` ^2.1.4 | Isar DB directory + platform paths |
| **Linting** | `flutter_lints` ^3.0.0 | Static analysis + recommended lints |
| **Code Gen** | `build_runner` ^2.4.8 + `isar_generator` 3.0.5 | Isar schema generation |
| **Design System** | Custom `VoidTheme` | Pure-black OLED palette, Material 3, priority color semantics |

---

## 📁 Project Structure

```
lib/
├── main.dart                         # App bootstrap, ProviderScope, SharedPreferences init, theme setup
├── core/
│   ├── storage/
│   │   ├── storage_providers.dart    # SharedPreferences provider (injected in main.dart)
│   │   └── isar_provider.dart        # Isar.open() FutureProvider — registers GlobalSettings / Habit / HabitLog schemas
│   └── theme/
│       ├── app_theme.dart            # VoidTheme: colors, dark ThemeData, SystemUiOverlay config
│       └── void_app_bar.dart         # Custom progress-aware AppBar used across all tabs
└── features/
    ├── navigation/
    │   ├── navigation_provider.dart  # VoidTab enum + StateProvider for active tab
    │   └── navigation_shell.dart     # Scaffold, Drawer sidebar, FAB routing, body switch-case
    ├── todo/
    │   ├── task_model.dart           # TodoItem, SubTask, TaskPriority (1-2-4) — JSON serialization
    │   ├── todo_provider.dart        # TodoListNotifier, todoConstraintsProvider, todoProgressProvider
    │   └── todo_view.dart            # Daily Inbox UI: progress bar, sorted cards, sub-tasks, add sheet
    ├── weekly/
    │   ├── weekly_model.dart         # WeeklyObjective, SubTask, WeeklyState, WeeklyPriority enum (5 tiers + weights)
    │   ├── weekly_provider.dart      # WeeklyNotifier, weighted global progress, countdown timer, adaptive status
    │   ├── weekly_view.dart          # Weekly overview: header clock, status pill, glass cards, review overlay
    │   └── weekly_detail_view.dart   # Hero-expanded objective detail with slider + sub-task list
    ├── focus/
    │   ├── focus_model.dart          # FocusState + FocusStatus enum (idle/running/paused/completed)
    │   ├── focus_provider.dart       # FocusNotifier: periodic save, resume on restart, custom duration math
    │   ├── focus_view.dart           # Timer ring, duration picker, transport controls
    │   └── void_mode_view.dart       # Full-screen distraction-free focus mode
    ├── habit/
    │   ├── habit_model.dart          # Isar collections: GlobalSettings, Habit, HabitLog (with composite index)
    │   ├── habit_model.g.dart        # Generated Isar schema code
    │   ├── habit_provider.dart       # HabitNotifier, habitLogsProvider family, todayLogProvider family
    │   ├── habit_view.dart           # Period setup flow, overview card, habit cards w/ heatmap + delete dialog
    │   ├── habit_heatmap.dart        # Period-grid heatmap CustomPainter
    │   └── create_habit_form.dart    # Bottom-sheet form for binary/incremental habit creation
    ├── notes/notes_view.dart         # Placeholder
    ├── vision/vision_view.dart       # Placeholder
    ├── timeline/timeline_view.dart   # Placeholder
    ├── stats/stats_view.dart         # Placeholder
    ├── docs/docs_view.dart           # Placeholder
    └── settings/settings_view.dart   # Placeholder
```

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK**: `>=3.3.0` (Dart 3.x null-safe)
- **Android Toolchain**: For physical/emulated Android builds (Nothing Phone 2a tested)
- **Windows Toolchain**: For desktop builds (Visual Studio 2022 C++ workload)

### Setup

```bash
# 1. Clone the project
git clone <repo-url>
cd Void

# 2. Install Dart/Flutter dependencies
flutter pub get

# 3. (If needed) Regenerate Isar schemas after modifying habit_model.dart
dart run build_runner build --delete-conflicting-outputs
```

### Run

```bash
# List connected devices
flutter devices

# Run on a specific device (example: Nothing Phone 2a serial)
flutter run -d 0004614AQ000415

# Run on Windows desktop
flutter run -d windows

# Debug build with verbose logging
flutter run -v
```

### Build

```bash
# Android APK (debug)
flutter build apk --debug

# Android APK (release)
flutter build apk --release

# Windows desktop executable
flutter build windows
```

### Analyze & Test

```bash
# Run the analyzer (enforces flutter_lints)
flutter analyze

# Run unit + widget tests
flutter test
```

---

## 🗄️ Persistence Architecture

Void uses a **hybrid local-storage strategy** tuned for performance and simplicity:

| Data Domain | Engine | Key / Schema | Notes |
| :--- | :--- | :--- | :--- |
| **Daily Tasks** | SharedPreferences | `void_tasks` | `List<String>` (JSON-encoded `TodoItem`) |
| **Weekly Objectives** | SharedPreferences | `void_weekly_state` | JSON object — `WeeklyState.toJson()` |
| **Focus Timer** | SharedPreferences | `void_focus_state` | JSON object — auto-saved every 10s during runs |
| **Habits + Logs** | Isar 3.x | `habits`, `habitLogs`, `globalSettings` | Composite unique index on `(habitId, date)`; cascade delete on habit removal |

All persistence is **local-first** — no network calls, no cloud sync, no telemetry.

---

## 🎨 Design Philosophy

Void was originally designed for the **Nothing Phone (2a)** and adheres to a strict minimalist ethos:

- **Pure Black Canvas**: `Color(0xFF000000)` everywhere for OLED power savings and the "ink on void" feel
- **Priority as Color Semantics**:
  - Critical → `#8B0000` (Deep Crimson)
  - Important → `#C29B00` (Muted Gold)
  - Default → `#2F2F2F` (Slate)
  - Completed → `#1B5E20` (Deep Forest Green)
- **High-Contrast Typography**: Uppercase, letter-spaced labels, monospaced countdown numerals
- **Tactile Feedback First**: Animations are purpose-driven (progress interpolation, completion fade) — never decorative

---

*Stay in the Void.* 🫡
