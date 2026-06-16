1. Core State & Data (The Foundation)✅
Set up TodoItem and SubTask models with UUIDs ✅
Using Riverpod NotifierProvider for state ✅
Defined the 1-2-4 scale for weights ✅
Applying the 99% to 100% rounding snap ✅
Uuid package used for all unique identifiers ✅

popup:
Place a minimalist Floating Action Button (+) at the bottom right of the screen.✅
Ensure the button has some basic aesthetic (will be polished later).✅
Set the FAB to trigger a showModalBottomSheet when clicked.✅
Design a simple, dark-mode Modal Bottom Sheet that slides up.✅
Ensure the background has a subtle blur or 10% opacity tint to separate it from the main "Void."
Make the background "tap-to-dismiss" logic optional since we’re adding a dedicated Cancel button.✅
Place the Text Field at the top of the sheet with "Add a task..." as the hint text.✅
Position the Priority Buttons (Red, Yellow, Grey) directly below the text field.✅
Future-Proofing: Leave a structured Column or Wrap space below the priority buttons for future Sub-task settings or sliders.✅
Cancel Button: A "Cancel" or "Close" button that clears any typed text and slides the sheet back down.✅
Add Button: A prominent "Add" button that triggers the taskListProvider to create the UUID and save the task.✅
The "Stay Open" Rule: When the "Add" button is clicked, the sheet must not call Navigator.pop().✅
Reset State: After adding, the text field should clear and the priority should reset to "Default," allowing you to rapid-fire your tasks.✅
Dismissal: The user manually closes the sheet by clicking "Cancel" or swiping the sheet down once they are finished.✅



2. The "Smart" Task Engine (Phase 2 Focus)
Implement adaptive sorting (Red > Yellow > Grey)✅
Add the Trash icon for deletion✅
Ensure deleting uncompleted tasks jumps the progress bar forward✅
Velocity Logic: Need to finish the math (Points % / Time %)✅
Global Progress Bar anchored at the top✅ 
Smooth interpolation animations for the progress bar✅
Incremental UI (e.g., 2/3 sub-tasks) on task rows✅

3. task system
organization of tasks: red tasks should be at the absolute top✅
yellow tasks should be in the middle✅
grey tasks should be at the bottom✅
completed tasks (Green) must sink to the bottom✅
Enforce the "One Critical Task" rule✅
there should be at most 3 important tasks✅
there should be between 7 - 10 tasks in the to do list max✅
the whole task element should have the background color that reflects its importance✅








Build the sidebar navigation between different features
Sidebar links: Inbox, Weekly, Timeline, and Focus Timer

4. Daily View & Input System
Make the "add a new task" field at the bottom of the screen✅
Conditional Input: Priority buttons only appear when typing focus✅
Design the "Void State" with quotes for when the list is empty

5. Weekly & Timeline Features
Design the layout for the weekly task view tab
Build the logic for the weekly task view tab
Build progress bars for the weekly task view tab
Build the weekly task view tab

6. Focus & Productivity Tools
Build a "focus timer" feature
Design the layout for the focus timer
Build the logic for the focus timer
Build the animation for the focus timer
Smart Nudges: "Day is 70% over, move task to Weekly?"

7. Visuals, Aesthetics & "The Slay"

Find a suitable color scheme (Nothing aesthetic: Dark mode, 10% tints)
Find a suitable font and font styles
Add a logo to the app
Add animation when completing tasks
Add haptics when completing tasks (Custom patterns for Nothing 2a)


UUID-based sync for future Web-to-Mobile consistency
Responsive Scaffold for Windows 11 vs. Nothing 2a
LayoutBuilder for the 900px width breakpoint
Mobile: Slide-out drawer
Desktop: Permanent pinned Bento Box sidebar







The Void Ecosystem: Sidebar & Module Architecture
Navigation (The Sidebar):
Hamburger Trigger: A minimal icon in the top task bar that toggles a sidebar

Menu Items:
Void To-Do List (Default/Daily View).
Weekly Manager (Long-term execution).
Pomodoro Timer (Focused work sessions).
Yearly Goals (High-level vision).
Bottom Section: A settings gear icon paired with a "Developer" or "Profile" slot.
The Weekly Manager (1-2-4 Logic 2.0):
Scale: Similar importance levels but with a Higher Reward progress bar (more intense animations or visual feedback upon completion).
Sync Potential: For now, keep it manual to avoid overengineering. If a Daily task relates to a Weekly goal, the user checks both. We can automate the "Sync" in a later sprint.

Focus Timer (Pomodoro):
Logic: Standard work/break intervals.
Void Style: Minimalist countdown, dark mode aesthetic, integrated with the current task list so you can see your active "Critical" task while the timer runs.

Yearly Goals (Vision Board):
Tracking: Simple progress logging for long-term objectives.
Mental Health Guard: Instead of "You are behind schedule," focus on "Current Progress vs. Time Elapsed" in a neutral, data-driven way.


habit tracker:
A feature to track daily habits, with a simple interface and a clear visual representation of progress.



add a simple timeline view for planning events or goals or tasks





add simple note taking functionality:
A feature to take notes on tasks, with a simple interface and a clear visual representation of progress.

build simple and aesthetic widgets for each of the apps functionalities like:
- habit tracker
- note taking
- weekly manager
- focus timer
- yearly goals
- mental health guard
- settings profile
- developer info



sophisticated notification system, with the ability to set reminders for tasks, weekly goals, and daily habits or even possibly custom notifications that the user chooses their strucutre or timing or content

add the ability to have multiple task lists or to do lists in the daily view, each with its own name


gamification:
add a stream functionality for the days that you complete the entire to do list you set for youself(or at least 70% of it if you are fine with that)
possibly add a plant in some secion in the app that grows the more you complete tasks, or gets smaller and dies if you miss a day or don't "feed it" completed tasks if that makes sense
have a sort of "score" that tracks the "points" of the tasks you complete, this should be calculated be summing up the points of each task you complete rather than just counting the number of tasks you complete, we could play with this idea a little by for example allowing the users to "purchase" a theme for the app or something like this, just to make it more fun 



add a documentation section for the app, explaining the features, the design, and the codebase.
can be copied from read.me or plan.md file


Settings & Profile:
Theme Toggle: Switch between Dark, Light, or Nothing-specific high-contrast modes.
Dev Info: A sleek "About the Developer" section for Ethan, featuring your Syrian/Jordanian roots or your full-stack journey.
add specific theme palletes to allow the user to choose from
allow the ability to change font size and font style


some bugs and problems and notes that I'm catching as I'm building the app:
sub tasks break when they are longer than a certain length
when adding a task, the focus should still be on the text field such that the user doesn't have to click on it again to type out the next task or next sub task
the app should be darker in view, or possibly have a default of light mode that can be changed later
the app bar is ugly
the "+" button could have "add a task" text in it
we could have circle like progress bar that has the completion percentage inside of it
"default" task should probably not exist as it already is the default anyways
the tasks shouldn't be seperated by  a line, but by a space or a small margin
have the ability to edit a task either in weekly tasks or daily tasks
add animation or stylistic effects for daily and weekly views
when wrting a sub task, and clicking 'add' or 'enter', the sub task should be added to the task list
remember to create a icon for the app and how it should be done
research how mobile widgets are built and how difficult is it












Weekly tasks Feature
Design the layout for the weekly task view tab
Build the logic for the weekly task view tab
Build progress bars for the weekly task view tab
Build the weekly task view tab
each task in the weekly view should have a theme or a theme color decided by the user, weekly tasks shouldn't be generic, as the user will keep doing them throughout an entire week, there should be a sort of vibe for each task choosen by the user, like a certain task being in a certain color or whatever
the weight of the tasks should be choosen by the user
the user should be able to drag task cards high or lower between other tasks based on what they think is high priority
think about having a limit on tasks or sub tasks in the weekly view
have some elements in the design to prompt urgency such as a countdown timer or a progress bar
have an obvious or central "weekly focus" task that the user can see at a glance
this task should be the one that the user is most important to complete in the week










Header & Adaptive Tracking
Reset Clock: Countdown timer that activates only after the first objective is created.
Manual Week Start: The "Week" is a 7-day countdown triggered by user action, not a fixed calendar.
Review Mode: When the timer hits zero, the view locks into a "Review" state where tasks are visible but the next week must be manually started.
Adaptive Status Logic: Compares Elapsed Time vs. Weighted Progress.
Status - CRUSHING IT: Progress is significantly ahead of the time-weighted target.
Status - ON TRACK: Progress is within a 15% buffer of the time-weighted target.
Status - BEHIND: Progress is more than 15% behind the expected completion for the current time elapsed.
Color States: Clock turns Nothing Red when < 24 hours remain in the 7-day cycle.

Global Progress (Overdrive)
Weighted Global Bar: Progress based on weights of Critical (6), Essential (4), Important (3), and Trivial (2).
Overdrive Points: Optional objectives (1 pt) push the bar beyond 100% when finished.
Interpolated Animation: Smooth linear movement for the global bar when local progress changes.

Objective Card (Glassmorphism)
Card Style: Black background with 5% white opacity tint and background blur.
Color Accent: 2px solid border on the left side using the user-selected color.
Priority Tags: Pills showing the tier (Critical, Essential, Important, Trivial, Optional).
Peek Mode: Displays the first 1-2 sub-tasks and the progress fraction (e.g., 2/8).

Interaction & Slider
Manual Slider: Accent-colored line at the card bottom with no handle for a minimalist look.
Progress Floor: Slider cannot be moved lower than the current sub-task completion percentage.
Reality Sync: Sub-task checks push the bar forward if they exceed the manual slide value.
Max Ceiling: Progress is capped at 100% locally to prevent UI overflow.

Optional Objectives
Downscaled Design: Cards are physically smaller to denote lower significance.
Bonus Contribution: Completion adds to the numerator of the global bar but not the denominator.
Ghost Styling: Low-opacity borders to keep focus on higher-tier objectives.

Constraints & Input System
Input Method: The agent decides the layout for inputting weekly objectives.
Input UI: A modal bottom sheet that slides up from the bottom (consistent with Daily View).
Objective Limit: Max 10 total objectives per week.
Tier Limits: Max 1 Critical objective and Max 2 Essential objectives.
Sub-task Limit: Max 10 sub-tasks per individual objective.
Hero Expansion: Tapping a card expands it via Hero animation to show the full sub-task list and the "Why" field.


















in the notes section I want to be able to add quotes that I can be reminded off, possible having a widget that pulls some of these quotes, or notes that are chatagorized as quotes if I choose to have a chategorization system, and view them on my phone screen