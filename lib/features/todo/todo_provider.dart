// import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:my_first_app/core/storage/storage_providers.dart';
import 'task_model.dart';

/// Manages the list of tasks and their persistence.
class TodoListNotifier extends StateNotifier<List<TodoItem>> {
  final Ref ref;
  static const _storageKey = 'void_tasks'; // Key for SharedPreferences

  TodoListNotifier(this.ref) : super([]) {
    _loadTasks(); // Load saved tasks on startup
  }

  final _uuid = const Uuid();

  /// Loads tasks from local storage and updates the state.
  void _loadTasks() {
    final prefs = ref.read(sharedPrefsProvider);
    final tasksJson = prefs.getStringList(_storageKey);

    if (tasksJson != null) {
      state = tasksJson.map((json) => TodoItem.fromJson(json)).toList();
    }
  }

  /// Persists the current list of tasks to local storage.
  Future<void> _saveTasks() async {
    final prefs = ref.read(sharedPrefsProvider);
    final tasksJson = state.map((task) => task.toJson()).toList();
    await prefs.setStringList(_storageKey, tasksJson);
  }

  /// Adds a new task with a specific priority and optional sub-tasks.
  void addTask(String title, TaskPriority priority, {List<String>? subTaskTitles}) {
    if (title.isEmpty) return;

    final subTasks = subTaskTitles != null
        ? subTaskTitles
            .map((t) => SubTask(uuid: _uuid.v4(), title: t))
            .toList()
        : <SubTask>[];

    final newTask = TodoItem(
      uuid: _uuid.v4(),
      title: title,
      priority: priority,
      subTasks: subTasks,
    );
    
    state = [...state, newTask];
    _saveTasks();
  }

  /// Toggles the completion status of a task by its UUID.
  /// If it has sub-tasks, it cannot be manually toggled.
  void toggleTask(String uuid) {
    state = [
      for (final task in state)
        if (task.uuid == uuid)
          // Parent task is only toggleable if it has NO sub-tasks
          task.subTasks.isEmpty 
              ? task.copyWith(isDone: !task.isDone) 
              : task
        else
          task
    ];
    _saveTasks();
  }

  /// Toggles a specific sub-task and updates parent completion status.
  void toggleSubTask(String parentUuid, String subTaskUuid) {
    state = [
      for (final task in state)
        if (task.uuid == parentUuid)
          _updateParentAfterSubTaskToggle(task, subTaskUuid)
        else
          task
    ];
    _saveTasks();
  }

  TodoItem _updateParentAfterSubTaskToggle(TodoItem parent, String subTaskUuid) {
    final updatedSubTasks = [
      for (final st in parent.subTasks)
        if (st.uuid == subTaskUuid)
          SubTask(uuid: st.uuid, title: st.title, isDone: !st.isDone)
        else
          st
    ];

    // Completion Logic: Parent is "completed" ONLY when all sub-tasks are checked.
    final allDone = updatedSubTasks.every((st) => st.isDone);
    
    return parent.copyWith(
      subTasks: updatedSubTasks,
      isDone: allDone,
    );
  }

  /// Removes a task from the list.
  void deleteTask(String uuid) {
    state = state.where((task) => task.uuid != uuid).toList();
    _saveTasks();
  }
}

/// The global provider for the task list state.
final todoListProvider =
    StateNotifierProvider<TodoListNotifier, List<TodoItem>>((ref) {
  return TodoListNotifier(ref);
});

/// Helper class to expose constraint status to the UI.
class TodoConstraints {
  final bool canAddMore;
  final bool canAddCritical;
  final bool canAddImportant;

  TodoConstraints({
    required this.canAddMore,
    required this.canAddCritical,
    required this.canAddImportant,
  });
}

/// Provider that checks if we've hit our 1-3-10 limits.
final todoConstraintsProvider = Provider<TodoConstraints>((ref) {
  final tasks = ref.watch(todoListProvider);

  final criticalCount =
      tasks.where((t) => t.priority == TaskPriority.high).length;
  final importantCount =
      tasks.where((t) => t.priority == TaskPriority.medium).length;

  return TodoConstraints(
    canAddMore: tasks.length < 10,
    canAddCritical: criticalCount < 1,
    canAddImportant: importantCount < 3,
  );
});

/// Holds both the progress percentage and the productivity velocity.
class ProgressStats {
  final double progress;
  final double velocity;

  ProgressStats({required this.progress, required this.velocity});
}

/// Calculated provider that implements the Dynamic Progress Calculation.
final todoProgressProvider = Provider<ProgressStats>((ref) {
  final tasks = ref.watch(todoListProvider);
  if (tasks.isEmpty) return ProgressStats(progress: 0.0, velocity: 0.0);

  double totalPointSum = 0;
  double earnedPoints = 0;

  for (final task in tasks) {
    final weight = task.priority.weight.toDouble();
    totalPointSum += weight;

    if (task.subTasks.isEmpty) {
      if (task.isDone) earnedPoints += weight;
    } else {
      // Subtask points = ParentPoints / NumberOfSubtasks
      final subTaskWeight = weight / task.subTasks.length;
      final completedSubTasks = task.subTasks.where((st) => st.isDone).length;
      earnedPoints += subTaskWeight * completedSubTasks;
    }
  }

  if (totalPointSum == 0) return ProgressStats(progress: 0.0, velocity: 0.0);

  double progress = earnedPoints / totalPointSum;

  // Snap to 100% if >= 98% (handles rounding issues)
  if (progress >= 0.98) progress = 1.0;

  // --- Legacy Velocity (maintained for now but text will be changed in UI) ---
  final now = DateTime.now();
  final startTime = DateTime(now.year, now.month, now.day, 9, 0);
  final endTime = DateTime(now.year, now.month, now.day, 17, 0);

  double timeProgress;
  if (now.isBefore(startTime)) {
    timeProgress = 0.001;
  } else if (now.isAfter(endTime)) {
    timeProgress = 1.0;
  } else {
    final totalDuration = endTime.difference(startTime).inSeconds;
    final elapsedDuration = now.difference(startTime).inSeconds;
    timeProgress = elapsedDuration / totalDuration;
  }

  final velocity = progress / timeProgress;

  return ProgressStats(progress: progress, velocity: velocity);
});
