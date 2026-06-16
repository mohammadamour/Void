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

## 🧭 Habit Tracker

The Habit Tracker helps users build sustainable routines through simple, flexible tracking and gentle feedback.

- **Purpose**: Capture daily habits, micro-habits, and routines with an emphasis on consistency and lightweight interactions.
- **Habit Types**: Supports binary (done/not done), numeric (counts, minutes), and timed session habits that can integrate with the Focus Timer.
- **UI & Interaction**: Compact habit cards with a priority stripe, a small progress ring, and a weekly heatmap; tap to mark complete, long-press for quick edit or add notes.
- **Streaks & Goals**: Visual streak counter, configurable targets per period, and subtle celebratory feedback when milestones are reached; completed habits receive the same green hue and fade effect used elsewhere.
- **Scheduling & Reminders**: Flexible recurrence (daily, weekdays, custom intervals) and local notifications for reminders. Reminders are opt-in and fully local.
- **Analytics**: Lightweight summaries—completion rate, current streak, best streak—and a simple calendar view; data can be exported as CSV for advanced analysis.
- **Integration**: Habit completions can be linked to Weekly Objectives and Daily tasks, and optionally attached to notes or habit-specific logs for context.
- **Persistence & Performance**: Data stored locally in Isar with efficient indices for fast queries; designed to be low-overhead and responsive on-device.
- **Privacy**: Local-first design—no cloud sync by default. Export/import options available for backups and manual migration.

---
*Stay in the Void.*
