import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';

import '../../core/format.dart';
import '../../core/storage.dart';
import 'plan_data.dart';

class SetLog {
  const SetLog({this.reps, this.done = false});

  final int? reps;
  final bool done;

  Map<String, dynamic> toMap() => {'reps': reps, 'done': done};

  factory SetLog.fromMap(Map<String, dynamic> m) =>
      SetLog(reps: (m['reps'] as num?)?.toInt(), done: m['done'] == true);
}

class WorkoutState {
  const WorkoutState({
    required this.session,
    required this.logs,
    required this.sessionsByDay,
  });

  /// 'A' or 'B' for today.
  final String session;

  /// key: 'yyyy-MM-dd|exerciseId|setIndex'
  final Map<String, SetLog> logs;

  /// key: 'yyyy-MM-dd', value: 'A' or 'B'
  final Map<String, String> sessionsByDay;

  static String key(String day, String exerciseId, int setIndex) =>
      '$day|$exerciseId|$setIndex';

  SetLog log(DateTime day, String exerciseId, int setIndex) =>
      logs[key(dayKey(day), exerciseId, setIndex)] ?? const SetLog();

  /// Reps from the most recent earlier day for this exercise and set.
  int? lastReps(DateTime today, String exerciseId, int setIndex) {
    final t = dayKey(today);
    String? bestDay;
    int? reps;
    logs.forEach((k, v) {
      final parts = k.split('|');
      if (parts.length != 3) return;
      if (parts[1] != exerciseId || parts[2] != '$setIndex') return;
      if (parts[0].compareTo(t) >= 0 || v.reps == null) return;
      if (bestDay == null || parts[0].compareTo(bestDay!) > 0) {
        bestDay = parts[0];
        reps = v.reps;
      }
    });
    return reps;
  }

  int doneCount(DateTime day, Session s) {
    var n = 0;
    for (final e in s.exercises) {
      for (var i = 0; i < e.sets; i++) {
        if (log(day, e.id, i).done) n++;
      }
    }
    return n;
  }

  /// Days ('yyyy-MM-dd') with at least one ticked set.
  Set<String> get trainedDays => {
        for (final e in logs.entries)
          if (e.value.done) e.key.split('|').first,
      };

  bool trainedOn(DateTime day) => trainedDays.contains(dayKey(day));

  /// Workouts done this week (weeks start on Monday), today included.
  int workoutsThisWeek(DateTime now) {
    final monday = dayKey(DateTime(now.year, now.month, now.day - (now.weekday - 1)));
    final today = dayKey(now);
    return trainedDays
        .where((d) => d.compareTo(monday) >= 0 && d.compareTo(today) <= 0)
        .length;
  }
}

class WorkoutCubit extends Cubit<WorkoutState> {
  WorkoutCubit() : super(_load());

  static Box get _sets => Boxes.box(Boxes.sets);
  static Box get _sessions => Boxes.box(Boxes.sessions);

  static WorkoutState _load() {
    final logs = <String, SetLog>{
      for (final k in _sets.keys)
        k.toString(): SetLog.fromMap(Map<String, dynamic>.from(_sets.get(k) as Map)),
    };
    final byDay = <String, String>{
      for (final k in _sessions.keys) k.toString(): _sessions.get(k).toString(),
    };

    // Today's session: whatever was chosen today, otherwise the opposite of
    // the last session actually trained (a day with at least one ticked set).
    final today = dayKey(DateTime.now());
    var session = byDay[today];
    if (session == null) {
      final trained = <String>{
        for (final e in logs.entries)
          if (e.value.done) e.key.split('|').first,
      };
      final past = trained
          .where((k) => k.compareTo(today) < 0 && byDay.containsKey(k))
          .toList()
        ..sort();
      session = past.isEmpty ? 'A' : (byDay[past.last] == 'A' ? 'B' : 'A');
    }
    return WorkoutState(session: session, logs: logs, sessionsByDay: byDay);
  }

  Future<void> setSession(String id) async {
    await _sessions.put(dayKey(DateTime.now()), id);
    emit(_load());
  }

  Future<void> setLog(String exerciseId, int setIndex, SetLog log) async {
    final today = dayKey(DateTime.now());
    await _sets.put(WorkoutState.key(today, exerciseId, setIndex), log.toMap());
    if (_sessions.get(today) == null) {
      await _sessions.put(today, state.session);
    }
    emit(_load());
  }
}
