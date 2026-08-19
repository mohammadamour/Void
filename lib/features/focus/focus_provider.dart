import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/core/storage/storage_providers.dart';
import 'focus_model.dart';

final focusProvider = StateNotifierProvider<FocusNotifier, FocusState>((ref) {
  return FocusNotifier(ref);
});

class FocusNotifier extends StateNotifier<FocusState> {
  final Ref ref;
  Timer? _timer;
  static const _storageKey = 'void_focus_state';

  FocusNotifier(this.ref) : super(FocusState()) {
    _loadState();
  }

  void _loadState() {
    final prefs = ref.read(sharedPrefsProvider);
    final stateJson = prefs.getString(_storageKey);
    if (stateJson != null) {
      state = FocusState.fromJson(stateJson);
      if (state.status == FocusStatus.running) {
        _resumeTimer();
      }
    }
  }

  Future<void> _saveState() async {
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setString(_storageKey, state.toJson());
  }

  void setCustomDuration(int hours, int minutes, int seconds) {
    if (state.status == FocusStatus.idle) {
      final totalSeconds = (hours * 3600) + (minutes * 60) + seconds;
      state = state.copyWith(
        initialSeconds: totalSeconds,
        remainingSeconds: totalSeconds,
      );
      _saveState();
    }
  }

  void setDuration(int minutes) {
    if (state.status == FocusStatus.idle) {
      final seconds = minutes * 60;
      state = state.copyWith(
        initialSeconds: seconds,
        remainingSeconds: seconds,
      );
      _saveState();
    }
  }

  void startTimer() {
    if (state.status == FocusStatus.idle || state.status == FocusStatus.paused) {
      state = state.copyWith(status: FocusStatus.running, lastTick: DateTime.now());
      _resumeTimer();
      _saveState();
    }
  }

  void pauseTimer() {
    if (state.status == FocusStatus.running) {
      _timer?.cancel();
      state = state.copyWith(status: FocusStatus.paused);
      _saveState();
    }
  }

  void resetTimer() {
    _timer?.cancel();
    state = state.copyWith(
      status: FocusStatus.idle,
      remainingSeconds: state.initialSeconds,
      lastTick: null,
    );
    _saveState();
  }

  void _resumeTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 0) {
        state = state.copyWith(
          remainingSeconds: state.remainingSeconds - 1,
          lastTick: DateTime.now(),
        );
        if (state.remainingSeconds % 10 == 0) _saveState(); // Periodic save
      } else {
        _timer?.cancel();
        state = state.copyWith(status: FocusStatus.completed);
        _saveState();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
