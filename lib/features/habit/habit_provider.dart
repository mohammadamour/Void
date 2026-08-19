import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../core/storage/isar_provider.dart';
import 'habit_model.dart'; // Ensure habit_model.g.dart is generated after updating habit_model.dart

// --- State Definitions ---
class HabitState {
  final GlobalSettings? globalSettings;
  final int activeTabIndex;
  final List<Habit> habits;

  HabitState({
    this.globalSettings,
    this.activeTabIndex = 0,
    this.habits = const [],
  });

  // Derived properties from globalSettings
  int get safePeriodDurationDays => (globalSettings?.periodDurationDays ?? 0);
  DateTime? get periodStartDate => globalSettings?.periodStartDate;
  DateTime? get periodEndDate => globalSettings?.periodEndDate;

  bool get isPeriodInitialized =>
      globalSettings != null &&
      periodStartDate != null &&
      safePeriodDurationDays >= 1;
  int get currentPeriodDay {
    if (periodStartDate == null) return 1;
    final now = DateTime.now();
    // System Clock Validation: Derive "Day X" from the actual system date vs. the stored startDate
    final diff = now.difference(periodStartDate!).inDays;
    return diff + 1;
  }

  int get daysLeftInPeriod {
    final duration = safePeriodDurationDays;
    if (periodStartDate == null || duration < 1) return 30;
    final now = DateTime.now();
    final diff = now.difference(periodStartDate!).inDays;
    return (duration - diff).clamp(0, duration);
  }

  HabitState copyWith({
    GlobalSettings? globalSettings,
    int? activeTabIndex,
    List<Habit>? habits,
  }) {
    return HabitState(
      globalSettings: globalSettings ?? this.globalSettings,
      activeTabIndex: activeTabIndex ?? this.activeTabIndex,
      habits: habits ?? this.habits,
    );
  }
}

// --- Providers ---

/// Global state provider for the main Habit feature logic.
final habitProvider = StateNotifierProvider<HabitNotifier, HabitState>((ref) {
  return HabitNotifier(ref);
});

/// Watches the single GlobalSettings document.
final globalSettingsProvider = StreamProvider<GlobalSettings?>((ref) {
  final isar = ref.watch(isarProvider).value;
  if (isar == null) return const Stream.empty();
  // GlobalSettings has a fixed ID of 1, ensuring a singleton.
  return isar.globalSettings.watchObject(1, fireImmediately: true);
});

/// Watches all habits, sorted by sortOrder.
final habitsProvider = StreamProvider<List<Habit>>((ref) {
  final isar = ref.watch(isarProvider).value;
  if (isar == null) return const Stream.empty();
  return isar.habits.where().sortBySortOrder().watch(fireImmediately: true);
});

/// Watches HabitLog entries for a specific habit within a date range.
/// Parameter: `(habitId, startDate, endDate)`
final habitLogsProvider =
    StreamProvider.family<List<HabitLog>, (int, DateTime, DateTime)>(
        (ref, params) {
  final isar = ref.watch(isarProvider).value;
  if (isar == null) return const Stream.empty();

  final (habitId, startDate, endDate) = params;
  return isar.habitLogs
      .filter()
      .habitIdEqualTo(habitId)
      .dateBetween(
        startDate.toUtc(),
        endDate.toUtc(),
        includeLower: true,
        includeUpper: true,
      )
      .watch(fireImmediately: true);
});

/// Watches today's HabitLog entry for a specific habit.
/// Parameter: `habitId`
final todayLogProvider = StreamProvider.family<HabitLog?, int>((ref, habitId) {
  final isar = ref.watch(isarProvider).value;
  if (isar == null) return const Stream.empty();

  final today = DateTime.now()
      .toUtc()
      .copyWith(hour: 0, minute: 0, second: 0, microsecond: 0, millisecond: 0);
  final tomorrow = today.add(const Duration(days: 1));

  return isar.habitLogs
      .filter()
      .habitIdEqualTo(habitId)
      .dateBetween(
        today,
        tomorrow,
        includeLower: true,
        includeUpper: false,
      ) // Use between for exact day
      .watch(fireImmediately: true)
      .map((logs) => logs.isNotEmpty ? logs.first : null);
});

// --- Notifier Logic ---

class HabitNotifier extends StateNotifier<HabitState> {
  final Ref ref;
  late final Future<Isar> _isarFuture;

  HabitNotifier(this.ref) : super(HabitState()) {
    _isarFuture = ref.read(isarProvider.future);
    _listenToGlobalSettings();
    _listenToHabits();
  }

  void _listenToGlobalSettings() {
    ref.listen<AsyncValue<GlobalSettings?>>(globalSettingsProvider,
        (previous, next) {
      next.whenOrNull(data: (settings) {
        state = state.copyWith(globalSettings: settings);
      });
    });
  }

  void _listenToHabits() {
    ref.listen<AsyncValue<List<Habit>>>(habitsProvider, (previous, next) {
      next.whenOrNull(data: (habits) {
        state = state.copyWith(habits: habits);
      });
    });
  }

  // Initializes/resets the global challenge period.
  Future<void> startFreshPeriod({
    required DateTime startDate,
    required int durationDays,
  }) async {
    final isar = await _isarFuture;
    final endDate = startDate.add(Duration(days: durationDays - 1));

    final settings = GlobalSettings()
      ..id = 1 // Enforce singleton ID
      ..periodStartDate = startDate.toUtc().copyWith(
          hour: 0, minute: 0, second: 0, microsecond: 0, millisecond: 0)
      ..periodDurationDays = durationDays.clamp(10, 45)
      ..periodEndDate = endDate.toUtc().copyWith(
          hour: 0, minute: 0, second: 0, microsecond: 0, millisecond: 0);
    await isar.writeTxn(() async {
      await isar.globalSettings
          .put(settings); // This will upsert due to fixed ID
    });

    // State will be updated via the globalSettingsProvider listener
  }

  Future<void> startDemoPeriod() async {
    final demoStartDate = DateTime.now()
        .toUtc()
        .subtract(const Duration(days: 7))
        .copyWith(
            hour: 0, minute: 0, second: 0, microsecond: 0, millisecond: 0);
    await startFreshPeriod(startDate: demoStartDate, durationDays: 30);
  }

  // Sets the active habit tab (though this UI concept might change, keeping for now)
  void setActiveTab(int index) {
    state = state.copyWith(activeTabIndex: index);
  }

  // Adds a new habit to the collection.
  Future<void> addHabit({
    required String name,
    required String icon,
    required int themeColorHex,
    required HabitType type,
    int? targetIncrements,
    String? incrementLabel,
    required int timesPerWeek,
    required NoteMode noteMode,
  }) async {
    final isar = await _isarFuture;
    final habit = Habit()
      ..name = name.trim().isEmpty ? 'HABIT' : name.trim()
      ..icon = icon.isEmpty ? '✅' : icon
      ..themeColorHex = themeColorHex
      ..type = type
      ..targetIncrements = (type == HabitType.incremental)
          ? targetIncrements?.clamp(1, 10)
          : null
      ..incrementLabel =
          (type == HabitType.incremental) ? incrementLabel?.trim() : null
      ..timesPerWeek = timesPerWeek.clamp(
          1, 7) // Adjusted clamp range as per spec implies more flexibility
      ..noteMode = noteMode
      ..createdAt = DateTime.now().toUtc()
      ..sortOrder =
          state.habits.length; // Simple sort order, can be refined later
    await isar.writeTxn(() async {
      await isar.habits.put(habit);
    });

    // State will be updated via the habitsProvider listener
  }

  /// Logs or updates a session for a given habit on a specific date.
  /// Allows retroactive logging.
  Future<void> logSession({
    required int habitId,
    required DateTime date,
    required int
        completedIncrements, // 1 for binary, 1-targetIncrements for incremental
    String? note,
  }) async {
    final isar = await _isarFuture;

    // Fetch habit to get its type and targetIncrements
    final habit = await isar.habits.get(habitId);
    if (habit == null) return;

    // Ensure completedIncrements is valid for the habit type
    int effectiveCompletedIncrements = completedIncrements;
    if (habit.type == HabitType.binary) {
      effectiveCompletedIncrements = 1; // Binary always logs 1 increment
    } else if (habit.type == HabitType.incremental) {
      if (habit.targetIncrements != null) {
        effectiveCompletedIncrements =
            completedIncrements.clamp(1, habit.targetIncrements!);
      } else {
        effectiveCompletedIncrements =
            1; // Fallback if targetIncrements not set for incremental
      }
    }

    final logEntry = HabitLog()
      ..habitId = habitId
      ..date = date.toUtc().copyWith(
          hour: 0,
          minute: 0,
          second: 0,
          microsecond: 0,
          millisecond: 0) // Store date only, UTC midnight
      ..completedIncrements = effectiveCompletedIncrements
      ..note = note
      ..loggedAt = DateTime.now().toUtc();

    await isar.writeTxn(() async {
      // Isar's put method will upsert if an entry with the same unique index (habitId, date) exists.
      await isar.habitLogs.put(logEntry);
    });

    // Providers for logs will automatically update.
  }

  /// Deletes a habit and all its associated log entries.
  Future<void> deleteHabit({
    required int habitId,
  }) async {
    final isar = await _isarFuture;

    await isar.writeTxn(() async {
      // Delete all habit logs for this habit
      await isar.habitLogs.filter().habitIdEqualTo(habitId).deleteAll();
      // Delete the habit itself
      await isar.habits.delete(habitId);
    });
  }

  /// Deletes placeholder/demo habits by exact name.
  Future<void> deleteHabitsByNames(List<String> habitNames) async {
    final isar = await _isarFuture;
    final lowerNames = habitNames
        .map((name) => name.trim().toLowerCase())
        .where((name) => name.isNotEmpty)
        .toSet();

    final habits = await isar.habits.where().findAll();
    final idsToDelete = habits
        .where((habit) => lowerNames.contains(habit.name.trim().toLowerCase()))
        .map((habit) => habit.id)
        .toList();

    if (idsToDelete.isEmpty) return;

    await isar.writeTxn(() async {
      for (final id in idsToDelete) {
        await isar.habitLogs.filter().habitIdEqualTo(id).deleteAll();
      }
      await isar.habits.deleteAll(idsToDelete);
    });
  }
}
