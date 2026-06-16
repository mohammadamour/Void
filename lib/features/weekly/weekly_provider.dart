import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:my_first_app/core/storage/storage_providers.dart';
import 'weekly_model.dart';

final weeklyProvider =
    StateNotifierProvider<WeeklyNotifier, WeeklyState>((ref) {
  return WeeklyNotifier(ref);
});

final weeklyProgressProvider = Provider<double>((ref) {
  final state = ref.watch(weeklyProvider);
  return _calculateGlobalProgress(state);
});

double _calculateGlobalProgress(WeeklyState state) {
  if (state.objectives.isEmpty) return 0.0;

  double totalWeightedPoints = 0;
  double earnedWeightedPoints = 0;

  for (final o in state.objectives) {
    if (o.priority == WeeklyPriority.optional) {
      if (o.isDone || o.effectiveProgress > 0) {
        earnedWeightedPoints += o.priority.weight * o.effectiveProgress;
      }
    } else {
      totalWeightedPoints += o.priority.weight;
      earnedWeightedPoints += o.priority.weight * o.effectiveProgress;
    }
  }

  if (totalWeightedPoints == 0) return 0.0;

  final progress = earnedWeightedPoints / totalWeightedPoints;
  return progress > 0.99 && progress < 1.0 ? 1.0 : progress; // Snap to 100%
}

class WeeklyNotifier extends StateNotifier<WeeklyState> {
  final Ref ref;
  static const _storageKey = 'void_weekly_state';
  final _uuid = const Uuid();
  Timer? _countdownTimer;

  WeeklyNotifier(this.ref) : super(WeeklyState()) {
    _loadState();
    _startTimer();
  }

  void _loadState() {
    final prefs = ref.read(sharedPrefsProvider);
    final stateJson = prefs.getString(_storageKey);
    if (stateJson != null) {
      state = WeeklyState.fromJson(stateJson);
      _checkReviewMode();
    }
  }

  Future<void> _saveState() async {
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setString(_storageKey, state.toJson());
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _checkReviewMode();
      // Trigger a state update to refresh the UI countdown even if no other data changed
      state = state.copyWith();
    });
  }

  void _checkReviewMode() {
    if (state.weekStartTime == null || state.isReviewMode) return;

    final now = DateTime.now();
    final endTime = state.weekStartTime!.add(const Duration(days: 7));

    if (now.isAfter(endTime)) {
      state = state.copyWith(isReviewMode: true);
      _saveState();
    }
  }

  void addObjective({
    required String title,
    required WeeklyPriority priority,
    String why = '',
    List<String> subTaskTitles = const [],
  }) {
    // Constraints Check
    if (state.objectives.length >= 10) return;
    if (priority == WeeklyPriority.critical &&
        state.objectives.any((o) => o.priority == WeeklyPriority.critical))
      return;
    if (priority == WeeklyPriority.essential &&
        state.objectives
                .where((o) => o.priority == WeeklyPriority.essential)
                .length >=
            2) return;

    final subTasks = subTaskTitles
        .take(10) // Max 10 sub-tasks
        .map((t) => SubTask(uuid: _uuid.v4(), title: t))
        .toList();

    final newObjective = WeeklyObjective(
      uuid: _uuid.v4(),
      title: title,
      why: why,
      priority: priority,
      subTasks: subTasks,
    );

    DateTime? newStartTime = state.weekStartTime;
    if (newStartTime == null) {
      newStartTime = DateTime.now();
    }

    state = state.copyWith(
      objectives: [...state.objectives, newObjective],
      weekStartTime: newStartTime,
    );
    _saveState();
  }

  void updateManualProgress(String uuid, double progress) {
    state = state.copyWith(
      objectives: [
        for (final o in state.objectives)
          if (o.uuid == uuid) o.copyWith(manualProgress: progress) else o
      ],
    );
    _saveState();
  }

  void toggleSubTask(String objectiveUuid, String subTaskUuid) {
    state = state.copyWith(
      objectives: [
        for (final o in state.objectives)
          if (o.uuid == objectiveUuid)
            _updateObjectiveSubTask(o, subTaskUuid)
          else
            o
      ],
    );
    _saveState();
  }

  WeeklyObjective _updateObjectiveSubTask(
      WeeklyObjective objective, String subTaskUuid) {
    final updatedSubTasks = [
      for (final st in objective.subTasks)
        if (st.uuid == subTaskUuid)
          SubTask(uuid: st.uuid, title: st.title, isDone: !st.isDone)
        else
          st
    ];

    final allDone =
        updatedSubTasks.isNotEmpty && updatedSubTasks.every((st) => st.isDone);

    return objective.copyWith(
      subTasks: updatedSubTasks,
      isDone: allDone,
    );
  }

  void editObjective({
    required String uuid,
    required String title,
    required WeeklyPriority priority,
    required String why,
    required List<SubTask> subTasks,
  }) {
    state = state.copyWith(
      objectives: [
        for (final o in state.objectives)
          if (o.uuid == uuid)
            o.copyWith(
              title: title,
              priority: priority,
              why: why,
              subTasks: subTasks,
              isDone: subTasks.isNotEmpty && subTasks.every((st) => st.isDone),
            )
          else
            o
      ],
    );
    _saveState();
  }

  void deleteObjective(String uuid) {
    state = state.copyWith(
      objectives: state.objectives.where((o) => o.uuid != uuid).toList(),
    );
    _saveState();
  }

  void resetWeeklyCycle() {
    state = state.copyWith(
      weekStartTime: DateTime.now(),
      isReviewMode: false,
    );
    _saveState();
  }

  void startNewWeek() {
    state = WeeklyState();
    _saveState();
  }

  // --- Calculated Properties ---

  String get adaptiveStatus {
    if (state.weekStartTime == null || state.objectives.isEmpty)
      return 'GET STARTED';

    final now = DateTime.now();
    final elapsed = now.difference(state.weekStartTime!);
    final totalDuration = const Duration(days: 7);

    final timeProgress = elapsed.inSeconds / totalDuration.inSeconds;
    final progress = _calculateGlobalProgress(state);

    if (progress > timeProgress + 0.15) return 'CRUSHING IT';
    if (progress < timeProgress - 0.15) return 'BEHIND';
    return 'ON TRACK';
  }

  Duration get remainingTime {
    if (state.weekStartTime == null) return const Duration(days: 7);
    final endTime = state.weekStartTime!.add(const Duration(days: 7));
    final remaining = endTime.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }
}
