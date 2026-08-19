import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/habit/habit_model.dart';

/// Isar instance for local persistence.
///
/// Why: the habit tracker needs Isar collections, but `Isar.open(...)` is
/// asynchronous, so we expose it as a FutureProvider and let features await it.
final isarProvider = FutureProvider<Isar>((ref) async {
  final dir = await getApplicationDocumentsDirectory();

  return Isar.open(
    [
      GlobalSettingsSchema,
      HabitSchema,
      HabitLogSchema,
    ],
    directory: dir.path,
  );
});
