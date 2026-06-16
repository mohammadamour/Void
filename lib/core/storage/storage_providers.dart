import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Central place for app-wide persistence providers.
///
/// Why: features (todo/weekly/focus/etc) need SharedPreferences but should not
/// duplicate provider wiring in `main.dart`.
final sharedPrefsProvider = Provider<SharedPreferences>((ref) {
  // Must be overridden in `ProviderScope` in `main.dart`.
  throw UnimplementedError('sharedPrefsProvider must be overridden in ProviderScope');
});

