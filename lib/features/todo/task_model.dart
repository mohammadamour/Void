import 'dart:convert';

/// Represents the effort required for a task using a 1-2-4 power scale.
enum TaskPriority {
  low(1, 'Default'),
  medium(2, 'Important'),
  high(4, 'Critical');

  final int weight; // Numeric value used in the progress formula
  final String label; // Human-readable name
  const TaskPriority(this.weight, this.label);
}

/// A smaller action item nested within a larger task.
class SubTask {
  final String uuid; // Unique identifier for the sub-task
  final String title; // What needs to be done
  final bool isDone; // Completion status

  SubTask({required this.uuid, required this.title, this.isDone = false});

  // Serialization helpers for saving to local storage
  Map<String, dynamic> toMap() =>
      {'uuid': uuid, 'title': title, 'isDone': isDone};
  factory SubTask.fromMap(Map<String, dynamic> map) => SubTask(
        uuid: map['uuid'] ?? '',
        title: map['title'] ?? '',
        isDone: map['isDone'] ?? false,
      );
}

/// The main data structure for a "Void" task.
class TodoItem {
  final String uuid; // Unique ID (UUID v4)
  final String title; // Main task description
  final bool isDone; // Overall completion status
  final TaskPriority priority; // Importance level (Low/Medium/High)
  final List<SubTask> subTasks; // Nested sub-tasks for Medium/High priorities

  TodoItem({
    required this.uuid,
    required this.title,
    this.isDone = false,
    this.priority = TaskPriority.low,
    this.subTasks = const [],
  });

  /// Returns a new TodoItem with updated fields, maintaining immutability.
  TodoItem copyWith({
    String? uuid,
    String? title,
    bool? isDone,
    TaskPriority? priority,
    List<SubTask>? subTasks,
  }) {
    return TodoItem(
      uuid: uuid ?? this.uuid,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
      subTasks: subTasks ?? this.subTasks,
    );
  }

  /// Converts the object into a Map for SharedPreferences storage.
  Map<String, dynamic> toMap() {
    return {
      'uuid': uuid,
      'title': title,
      'isDone': isDone,
      'priority': priority.name,
      'subTasks': subTasks.map((x) => x.toMap()).toList(),
    };
  }

  /// Creates a TodoItem from a Map retrieved from storage.
  factory TodoItem.fromMap(Map<String, dynamic> map) {
    return TodoItem(
      uuid: map['uuid'] ?? '',
      title: map['title'] ?? '',
      isDone: map['isDone'] ?? false,
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == map['priority'],
        orElse: () => TaskPriority.low,
      ),
      subTasks: List<SubTask>.from(
        (map['subTasks'] ?? []).map((x) => SubTask.fromMap(x)),
      ),
    );
  }

  String toJson() => json.encode(toMap());
  factory TodoItem.fromJson(String source) =>
      TodoItem.fromMap(json.decode(source));
}
