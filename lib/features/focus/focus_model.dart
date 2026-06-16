import 'dart:convert';

enum FocusStatus { idle, running, paused, completed }

class FocusState {
  final int initialSeconds;
  final int remainingSeconds;
  final FocusStatus status;
  final DateTime? lastTick;

  FocusState({
    this.initialSeconds = 1500, // 25 minutes default
    this.remainingSeconds = 1500,
    this.status = FocusStatus.idle,
    this.lastTick,
  });

  FocusState copyWith({
    int? initialSeconds,
    int? remainingSeconds,
    FocusStatus? status,
    DateTime? lastTick,
  }) {
    return FocusState(
      initialSeconds: initialSeconds ?? this.initialSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      status: status ?? this.status,
      lastTick: lastTick ?? this.lastTick,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'initialSeconds': initialSeconds,
      'remainingSeconds': remainingSeconds,
      'status': status.index,
      'lastTick': lastTick?.toIso8601String(),
    };
  }

  factory FocusState.fromMap(Map<String, dynamic> map) {
    return FocusState(
      initialSeconds: map['initialSeconds'] ?? 1500,
      remainingSeconds: map['remainingSeconds'] ?? 1500,
      status: FocusStatus.values[map['status'] ?? 0],
      lastTick: map['lastTick'] != null ? DateTime.parse(map['lastTick']) : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory FocusState.fromJson(String source) => FocusState.fromMap(json.decode(source));
}
