import 'package:isar/isar.dart';

part 'habit_model.g.dart';

// --- Enums ---
enum HabitType {
  binary,
  incremental,
}

enum NoteMode {
  off,
  optional,
  required,
}

// --- Collections ---

/// Stores global settings, primarily the single challenge period.
@collection
class GlobalSettings {
  // Enforce singleton by always using ID 1 for the global settings.
  Id id = 1;
  DateTime? periodStartDate;

  /// Cycle duration in days (10-45).
  int periodDurationDays = 30;

  DateTime?
      periodEndDate; // Computed: start + duration - 1. Stored for simplicity as per spec.
}

/// Represents a single habit being tracked.
@collection
class Habit {
  Id id = Isar.autoIncrement;

  /// Display name (what the user sees).
  late String name;

  /// Emoji/string icon.
  String icon = '✅';

  /// Theme color for the habit, stored as a hex integer (e.g. 0xFF00FFAA).
  int themeColorHex = 0xFF00FFAA;

  /// Type of habit: binary (done/not done) or incremental (partially completed).
  @Enumerated(EnumType.ordinal)
  late HabitType type;

  /// Target number of increments for incremental habits. Null if binary.
  int? targetIncrements;

  /// Label for increments, e.g., "sessions", "glasses". Null if binary.
  String? incrementLabel;

  /// Target frequency per week (e.g., 4 times per week).
  int timesPerWeek = 3;

  /// How notes are handled for this habit.
  @Enumerated(EnumType.ordinal)
  late NoteMode noteMode;

  /// Timestamp of when the habit was created.
  late DateTime createdAt;

  /// For manual reordering in the future.
  late int sortOrder;

  Habit();
}

/// Stores individual log entries for habits. One document per day per habit.
@collection
class HabitLog {
  Id id = Isar.autoIncrement;

  /// Links to Habit.id.
  /// A unique compound index on (habitId, date) ensures only one log per habit per day.
  @Index(composite: [CompositeIndex('date')], unique: true)
  late int habitId;

  /// Date of the log entry (time set to midnight, UTC).
  late DateTime date;

  /// For binary: always 1.
  /// For incremental: 1-targetIncrements based on percentage tapped.
  late int completedIncrements;

  /// Optional log note. Null if noteMode is off.
  String? note;

  /// Full timestamp of when the log was created/updated.
  late DateTime loggedAt;

  HabitLog();
}
