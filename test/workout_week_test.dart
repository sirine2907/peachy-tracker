import 'package:flutter_test/flutter_test.dart';
import 'package:peachy/features/workout/workout_cubit.dart';

void main() {
  // Wed 2 Dec 2026; the week started Mon 30 Nov.
  final wed = DateTime(2026, 12, 2, 19);

  WorkoutState stateWith(Map<String, SetLog> logs) =>
      WorkoutState(session: 'A', logs: logs, sessionsByDay: const {});

  test('counts trained days this week only', () {
    final st = stateWith({
      '2026-11-27|squat|0': const SetLog(reps: 15, done: true), // last week
      '2026-11-30|squat|0': const SetLog(reps: 15, done: true), // Mon
      '2026-11-30|squat|1': const SetLog(reps: 15, done: true), // same day
      '2026-12-01|squat|0': const SetLog(reps: 12, done: false), // not ticked
      '2026-12-02|hip_thrust|0': const SetLog(reps: 12, done: true), // today
    });
    expect(st.workoutsThisWeek(wed), 2);
    expect(st.trainedOn(DateTime(2026, 11, 30)), isTrue);
    expect(st.trainedOn(DateTime(2026, 12, 1)), isFalse);
  });

  test('last reps come from an earlier day', () {
    final st = stateWith({
      '2026-11-30|squat|0': const SetLog(reps: 13, done: true),
      '2026-12-02|squat|0': const SetLog(reps: 15, done: true),
    });
    expect(st.lastReps(wed, 'squat', 0), 13);
  });
}
