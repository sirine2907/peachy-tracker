import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'plan_data.dart';
import 'workout_cubit.dart';

const kWorkoutsPerWeek = 3;

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  /// Set when you tap "Train anyway" on a rest day.
  String _trainAnywayDay = '';

  @override
  Widget build(BuildContext context) {
    final st = context.watch<WorkoutCubit>().state;
    final session = sessions[st.session] ?? sessionA;
    final now = DateTime.now();
    final done = st.doneCount(now, session);
    final week = st.workoutsThisWeek(now);
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    // Rest screens only show if you haven't started training today.
    _RestKind? rest;
    if (!st.trainedOn(now) && _trainAnywayDay != dayKey(now)) {
      if (week >= kWorkoutsPerWeek) {
        rest = _RestKind.weekDone;
      } else if (st.trainedOn(yesterday)) {
        rest = _RestKind.restDay;
      }
    }

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Workout', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            ),
            if (rest == null)
              PillToggle<String>(
                options: const {'A': 'Session A', 'B': 'Session B'},
                value: st.session,
                onChanged: (v) => context.read<WorkoutCubit>().setSession(v),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (rest != null)
          _RestCard(
            kind: rest,
            next: session,
            week: week,
            onTrainAnyway: () => setState(() => _trainAnywayDay = dayKey(DateTime.now())),
          )
        else ...[
          _SessionHero(session: session, done: done, week: week),
          const SizedBox(height: 20),
          for (final ex in session.exercises) ...[
            ExerciseCard(key: ValueKey('${session.id}-${ex.id}'), exercise: ex),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}

enum _RestKind { restDay, weekDone }

/// Little "this week" dots: filled for each workout done.
class _WeekDots extends StatelessWidget {
  const _WeekDots({required this.week, required this.onDark});

  final int week;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final empty = onDark ? Colors.white.withValues(alpha: 0.18) : context.track;
    final text = onDark ? Colors.white.withValues(alpha: 0.75) : context.muted;
    return Row(
      children: [
        for (var i = 0; i < kWorkoutsPerWeek; i++)
          Container(
            width: 14,
            height: 14,
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < week ? Peach.accent : empty,
            ),
          ),
        const SizedBox(width: 4),
        Text(
          '${week > kWorkoutsPerWeek ? kWorkoutsPerWeek : week}/$kWorkoutsPerWeek workouts this week',
          style: TextStyle(color: text, fontWeight: FontWeight.w800, fontSize: 13),
        ),
      ],
    );
  }
}

class _RestCard extends StatelessWidget {
  const _RestCard({
    required this.kind,
    required this.next,
    required this.week,
    required this.onTrainAnyway,
  });

  final _RestKind kind;
  final Session next;
  final int week;
  final VoidCallback onTrainAnyway;

  @override
  Widget build(BuildContext context) {
    final weekDone = kind == _RestKind.weekDone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PeachCard(
          color: Peach.plum,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(weekDone ? '🎉' : '💤', style: const TextStyle(fontSize: 44)),
              const SizedBox(height: 10),
              Text(
                weekDone ? 'Week done!' : 'Rest day',
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                weekDone
                    ? 'You did all your workouts this week. Rest until Monday and keep eating well.'
                    : 'You trained yesterday. Your muscles grow while you rest, so take today off.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontWeight: FontWeight.w700, height: 1.4),
              ),
              const SizedBox(height: 18),
              _WeekDots(week: week, onDark: true),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PeachCard(
          child: Row(
            children: [
              const IconBadge(icon: Icons.event_rounded, color: Peach.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weekDone ? 'Next week starts with' : 'Next up',
                      style: TextStyle(color: context.muted, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    Text(
                      'Session ${next.id} · ${next.title}',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: onTrainAnyway,
          child: Text(
            'Train anyway',
            style: TextStyle(color: context.muted, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

/// Dark hero card, like the kit's "Back Workout" card.
class _SessionHero extends StatelessWidget {
  const _SessionHero({required this.session, required this.done, required this.week});

  final Session session;
  final int done;
  final int week;

  @override
  Widget build(BuildContext context) {
    final total = session.totalSets;
    final complete = done >= total;
    return PeachCard(
      color: Peach.plum,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              'SESSION ${session.id}',
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1),
            ),
          ),
          const SizedBox(height: 12),
          Text(session.title,
              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(session.subtitle,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontWeight: FontWeight.w600)),
          const SizedBox(height: 18),
          Row(
            children: [
              _stat('${session.exercises.length}', 'exercises'),
              _stat('$total', 'sets'),
              _stat('~${session.minutes}', 'min'),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SoftBar(
                  value: total == 0 ? 0 : done / total,
                  color: complete ? Peach.green : Peach.accent,
                  height: 10,
                  background: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              const SizedBox(width: 12),
              Text('$done/$total',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 16),
          _WeekDots(week: week, onDark: true),
          if (complete) ...[
            const SizedBox(height: 14),
            const Text('Session complete! Your glutes thank you 🍑',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ],
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
          Text(label,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class ExerciseCard extends StatelessWidget {
  const ExerciseCard({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<WorkoutCubit>().state;
    final now = DateTime.now();
    var doneSets = 0;
    for (var i = 0; i < exercise.sets; i++) {
      if (st.log(now, exercise.id, i).done) doneSets++;
    }
    final allDone = doneSets == exercise.sets;

    return PeachCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                icon: allDone ? Icons.check_rounded : Icons.fitness_center_rounded,
                color: allDone ? Peach.green : Peach.accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exercise.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                    Text(exercise.target,
                        style: const TextStyle(color: Peach.accent, fontWeight: FontWeight.w800, fontSize: 13)),
                  ],
                ),
              ),
              Text('$doneSets/${exercise.sets}',
                  style: TextStyle(color: context.muted, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          Text(exercise.tip, style: TextStyle(color: context.muted, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          for (var i = 0; i < exercise.sets; i++)
            SetRow(key: ValueKey('${exercise.id}-$i'), exercise: exercise, index: i),
        ],
      ),
    );
  }
}

/// One set: tick it off and write how many reps you did.
class SetRow extends StatefulWidget {
  const SetRow({super.key, required this.exercise, required this.index});

  final Exercise exercise;
  final int index;

  @override
  State<SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<SetRow> {
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final log = context.read<WorkoutCubit>().state.log(DateTime.now(), widget.exercise.id, widget.index);
    _ctrl.text = log.reps?.toString() ?? '';
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    final cubit = context.read<WorkoutCubit>();
    final log = cubit.state.log(DateTime.now(), widget.exercise.id, widget.index);
    final nowDone = !log.done;
    var reps = int.tryParse(_ctrl.text.trim());
    if (nowDone && reps == null) {
      reps = widget.exercise.reps;
      _ctrl.text = '$reps';
    }
    cubit.setLog(widget.exercise.id, widget.index, SetLog(reps: reps, done: nowDone));
  }

  void _onReps(String value) {
    final cubit = context.read<WorkoutCubit>();
    final log = cubit.state.log(DateTime.now(), widget.exercise.id, widget.index);
    cubit.setLog(widget.exercise.id, widget.index, SetLog(reps: int.tryParse(value.trim()), done: log.done));
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<WorkoutCubit>().state;
    final now = DateTime.now();
    final done = st.log(now, widget.exercise.id, widget.index).done;
    final last = st.lastReps(now, widget.exercise.id, widget.index);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          GestureDetector(
            onTap: _toggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? Peach.accent : Colors.transparent,
                border: Border.all(color: done ? Peach.accent : context.muted, width: 2),
              ),
              child: done ? const Icon(Icons.check_rounded, color: Colors.white, size: 20) : null,
            ),
          ),
          const SizedBox(width: 12),
          Text('Set ${widget.index + 1}', style: const TextStyle(fontWeight: FontWeight.w800)),
          const Spacer(),
          if (last != null) ...[
            Text('last $last', style: TextStyle(color: context.muted, fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(width: 10),
          ],
          SizedBox(
            width: 72,
            child: TextField(
              controller: _ctrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              onChanged: _onReps,
              style: const TextStyle(fontWeight: FontWeight.w900),
              decoration: peachInput(context, hint: '${widget.exercise.reps}', dense: true),
            ),
          ),
          const SizedBox(width: 6),
          Text('reps', style: TextStyle(color: context.muted, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
