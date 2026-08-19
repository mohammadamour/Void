# 🌌 Void Dashboard

---

### ✅ Completed
- [x] **Core State & Data**
  - Set up TodoItem and SubTask models with UUIDs
  - Using Riverpod NotifierProvider for state
  - Defined the 1-2-4 scale for weights
  - Applying the 99% to 100% rounding snap
  - Uuid package used for all unique identifiers
- [x] **Popup Entry System**
  - Minimalist Floating Action Button (+) at the bottom right
  - showModalBottomSheet trigger
  - Dark-mode Modal Bottom Sheet that slides up
  - TextField at the top with "Add a task..." hint
  - Priority Buttons (Red, Yellow, Grey) directly below
  - Cancel & Add buttons with "Stay Open" rule for rapid-fire
  - Reset State: Clear field and reset to "Default" after adding
- [x] **The "Smart" Task Engine**
  - Adaptive sorting (Red > Yellow > Grey > Green sinks to bottom)
  - Trash icon for deletion
  - Deleting uncompleted tasks jumps progress bar forward
  - Global Progress Bar anchored at top with smooth interpolation
  - Incremental UI (e.g., 2/3 sub-tasks) on task rows
  - Enforce constraints: Max 1 Critical, Max 3 Important, 7-10 total tasks
- [x] **Infrastructure**
  - Sidebar navigation shell (Inbox, Weekly, Timeline, Focus Timer)
  - Android Build & Physical Device Sync

---

### 🔥 Current Focus
| Task | Priority |
| :--- | :--- |
| **Weekly Objectives Phase 3** | High |
| **Adaptive Tracking & Logic** | High |
| **Interaction & Slider Sync** | Medium |

- [ ] **Header & Adaptive Tracking**
  - Reset Clock: Countdown timer that activates only after the first objective is created.
  - Manual Week Start: The "Week" is a 7-day countdown triggered by user action, not a fixed calendar.
  - Review Mode: When the timer hits zero, the view locks into a "Review" state where tasks are visible but the next week must be manually started.
  - Adaptive Status Logic: Compares Elapsed Time vs. Weighted Progress.
    - Status - CRUSHING IT: Progress is significantly ahead of the time-weighted target.
    - Status - ON TRACK: Progress is within a 15% buffer of the time-weighted target.
    - Status - BEHIND: Progress is more than 15% behind the expected completion for the current time elapsed.
  - Color States: Clock turns Nothing Red when < 24 hours remain in the 7-day cycle.
- [ ] **Global Progress (Overdrive)**
  - Weighted Global Bar: Progress based on weights of Critical (6), Essential (4), Important (3), and Trivial (2).
  - Overdrive Points: Optional objectives (1 pt) push the bar beyond 100% when finished.
  - Interpolated Animation: Smooth linear movement for the global bar when local progress changes.
- [ ] **Objective Card (Glassmorphism)**
  - Card Style: Black background with 5% white opacity tint and background blur.
  - Color Accent: 2px solid border on the left side using the user-selected color.
  - Priority Tags: Pills showing the tier (Critical, Essential, Important, Trivial, Optional).
  - Peek Mode: Displays the first 1-2 sub-tasks and the progress fraction (e.g., 2/8).
- [ ] **Interaction & Slider**
  - Manual Slider: Accent-colored line at the card bottom with no handle for a minimalist look.
  - Progress Floor: Slider cannot be moved lower than the current sub-task completion percentage.
  - Reality Sync: Sub-task checks push the bar forward if they exceed the manual slide value.
  - Max Ceiling: Progress is capped at 100% locally to prevent UI overflow.
- [ ] **Optional Objectives**
  - Downscaled Design: Cards are physically smaller to denote lower significance.
  - Bonus Contribution: Completion adds to the numerator of the global bar but not the denominator.
  - Ghost Styling: Low-opacity borders to keep focus on higher-tier objectives.
- [ ] **Constraints & Input System**
  - Input Method: The agent decides the layout for inputting weekly objectives.
  - Input UI: A modal bottom sheet that slides up from the bottom (consistent with Daily View).
  - Objective Limit: Max 10 total objectives per week.
  - Tier Limits: Max 1 Critical objective and Max 2 Essential objectives.
  - Sub-task Limit: Max 10 sub-tasks per individual objective.
  - Hero Expansion: Tapping a card expands it via Hero animation to show the full sub-task list and the "Why" field.

---

### 📍 Up Next
- [ ] **Focus & Productivity Tools**
  - Build a "focus timer" feature (Pomodoro work/break intervals)
  - Void Style: Minimalist countdown, dark mode aesthetic
  - Integrated with task list: See active "Critical" task while timer runs
  - Smart Nudges: "Day is 70% over, move task to Weekly?"
- [ ] **Timeline & Features**
  - Simple timeline view for planning events or goals
  - Habit tracker: Simple interface with clear visual representation of progress
  - Simple note taking functionality on tasks
- [ ] **Widgets & Ecosystem**
  - Build simple/aesthetic widgets for: Habit tracker, Note taking, Weekly manager, Focus timer, Yearly goals, Mental Health Guard, Settings profile, Dev info.
- [ ] **Notifications**
  - Sophisticated system: Reminders for tasks, weekly goals, habits
  - Custom notifications: User-defined structure, timing, and content.
- [ ] **Daily View Refinement**
  - Multiple task lists or to-do lists in daily view with names
  - Void State design with quotes for empty lists
  - Conditional Input: Priority buttons only appear when typing focus

---

### 💭 Brainstorming
- [ ] **Gamification**
  - Streak functionality: Complete entire list (or 70%) to maintain streak
  - Growth logic: A plant that grows with completed tasks or dies if fed poorly
  - Scoring: Sum of task points (1-2-4) to "purchase" app themes
- [ ] **Yearly Goals (Vision Board)**
  - Simple progress logging for long-term objectives
  - Mental Health Guard: "Current Progress vs. Time Elapsed" in a neutral, data-driven way
- [ ] **Aesthetics & "The Slay"**
  - Logo implementation
  - Custom haptics for Nothing 2a
  - Documentation section: Features, design, codebase (copied from README/Plan)
- [ ] **Settings & Profile**
  - Theme Toggle: Dark, Light, or Nothing-specific high-contrast modes
  - Dev Info: Ethan's full-stack journey and Syrian/Jordanian roots
  - Font customization: Change size and style
- [ ] **Bugs, Problems & UX Notes**
  - Sub-tasks break when longer than certain length
  - Maintain focus on text field after adding (no extra clicks)
  - UI refinement: ugly app bar, "+" button with text, circle progress bars
  - UX: Margin/space between tasks instead of lines, Edit functionality (Weekly/Daily)
- [ ] **Technical Roadmap**
  - UUID-based sync for Web-to-Mobile consistency
  - Responsive Scaffold: Windows 11 vs. Nothing 2a (900px breakpoint)
  - Mobile: Slide-out drawer | Desktop: Pinned Bento Box sidebar
