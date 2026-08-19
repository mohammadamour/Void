import 'dart:convert';

enum WeeklyPriority {
  critical,
  essential,
  important,
  trivial,
  optional,
}

extension WeeklyPriorityX on WeeklyPriority {
  String get label {
    switch (this) {
      case WeeklyPriority.critical:
        return 'Critical';
      case WeeklyPriority.essential:
        return 'Essential';
      case WeeklyPriority.important:
        return 'Important';
      case WeeklyPriority.trivial:
        return 'Trivial';
      case WeeklyPriority.optional:
        return 'Optional';
    }
  }

  double get weight {
    switch (this) {
      case WeeklyPriority.critical:
        return 5.0;
      case WeeklyPriority.essential:
        return 4.0;
      case WeeklyPriority.important:
        return 3.0;
      case WeeklyPriority.trivial:
        return 2.0;
      case WeeklyPriority.optional:
        return 1.0;
    }
  }
}

class SubTask {
  final String uuid;
  final String title;
  final bool isDone;

  SubTask({
    required this.uuid,
    required this.title,
    this.isDone = false,
  });

  SubTask copyWith({
    String? uuid,
    String? title,
    bool? isDone,
  }) {
    return SubTask(
      uuid: uuid ?? this.uuid,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'title': title,
      'isDone': isDone,
    };
  }

  factory SubTask.fromJson(Map<String, dynamic> json) {
    return SubTask(
      uuid: json['uuid'] as String? ?? '',
      title: json['title'] as String? ?? '',
      isDone: json['isDone'] as bool? ?? false,
    );
  }
}

class WeeklyObjective {
  final String uuid;
  final String title;
  final String why;
  final WeeklyPriority priority;
  final List<SubTask> subTasks;
  final bool isDone;
  final double manualProgress;

  WeeklyObjective({
    required this.uuid,
    required this.title,
    this.why = '',
    this.priority = WeeklyPriority.trivial,
    this.subTasks = const [],
    this.isDone = false,
    this.manualProgress = 0.0,
  });

  double get effectiveProgress {
    if (subTasks.isEmpty) {
      return manualProgress.clamp(0.0, 1.0);
    }

    final completed = subTasks.where((st) => st.isDone).length;
    final progress = completed / subTasks.length;
    return manualProgress.clamp(progress, 1.0);
  }

  WeeklyObjective copyWith({
    String? uuid,
    String? title,
    String? why,
    WeeklyPriority? priority,
    List<SubTask>? subTasks,
    bool? isDone,
    double? manualProgress,
  }) {
    return WeeklyObjective(
      uuid: uuid ?? this.uuid,
      title: title ?? this.title,
      why: why ?? this.why,
      priority: priority ?? this.priority,
      subTasks: subTasks ?? this.subTasks,
      isDone: isDone ?? this.isDone,
      manualProgress: manualProgress ?? this.manualProgress,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'title': title,
      'why': why,
      'priority': priority.name,
      'subTasks': subTasks.map((st) => st.toJson()).toList(),
      'isDone': isDone,
      'manualProgress': manualProgress,
    };
  }

  factory WeeklyObjective.fromJson(Map<String, dynamic> json) {
    return WeeklyObjective(
      uuid: json['uuid'] as String? ?? '',
      title: json['title'] as String? ?? '',
      why: json['why'] as String? ?? '',
      priority: WeeklyPriority.values.firstWhere(
        (p) => p.name == json['priority'] as String?,
        orElse: () => WeeklyPriority.trivial,
      ),
      subTasks: (json['subTasks'] as List<dynamic>?)
              ?.map((item) => SubTask.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      isDone: json['isDone'] as bool? ?? false,
      manualProgress: (json['manualProgress'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class WeeklyState {
  final List<WeeklyObjective> objectives;
  final DateTime? weekStartTime;
  final bool isReviewMode;

  WeeklyState({
    this.objectives = const [],
    this.weekStartTime,
    this.isReviewMode = false,
  });

  WeeklyState copyWith({
    List<WeeklyObjective>? objectives,
    DateTime? weekStartTime,
    bool? isReviewMode,
  }) {
    return WeeklyState(
      objectives: objectives ?? this.objectives,
      weekStartTime: weekStartTime ?? this.weekStartTime,
      isReviewMode: isReviewMode ?? this.isReviewMode,
    );
  }

  String toJson() {
    return jsonEncode({
      'objectives': objectives.map((o) => o.toJson()).toList(),
      'weekStartTime': weekStartTime?.toIso8601String(),
      'isReviewMode': isReviewMode,
    });
  }

  factory WeeklyState.fromJson(String jsonString) {
    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    return WeeklyState(
      objectives: (data['objectives'] as List<dynamic>?)
              ?.map((item) =>
                  WeeklyObjective.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      weekStartTime: data['weekStartTime'] != null
          ? DateTime.tryParse(data['weekStartTime'] as String)
          : null,
      isReviewMode: data['isReviewMode'] as bool? ?? false,
    );
  }
}
