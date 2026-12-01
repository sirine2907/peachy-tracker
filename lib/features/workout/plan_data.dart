class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    required this.tip,
    this.perLeg = false,
  });

  final String id;
  final String name;
  final int sets;
  final int reps;
  final String tip;
  final bool perLeg;

  String get target => '$sets × $reps${perLeg ? ' / leg' : ''}';
}

class Session {
  const Session({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.exercises,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<Exercise> exercises;

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets);
  int get minutes => (totalSets * 2.5).round();
}

const sessionA = Session(
  id: 'A',
  title: 'Glutes & quads',
  subtitle: 'Squats · hip thrusts · lunges · bridges',
  exercises: [
    Exercise(id: 'squat', name: 'Squats', sets: 3, reps: 15,
        tip: 'Sit back like into a chair, knees follow your toes.'),
    Exercise(id: 'hip_thrust', name: 'Hip thrusts', sets: 4, reps: 12,
        tip: 'Shoulders on the sofa, squeeze 1 sec at the top, chin tucked.'),
    Exercise(id: 'reverse_lunge', name: 'Reverse lunges', sets: 3, reps: 10, perLeg: true,
        tip: 'Step back, front knee stays over the ankle.'),
    Exercise(id: 'glute_bridge', name: 'Glute bridges', sets: 3, reps: 15,
        tip: 'Push through your heels, ribs down, pause at the top.'),
  ],
);

const sessionB = Session(
  id: 'B',
  title: 'Legs & glutes',
  subtitle: 'Split squats · sumo · RDL · kicks',
  exercises: [
    Exercise(id: 'bulgarian', name: 'Bulgarian split squats', sets: 3, reps: 10, perLeg: true,
        tip: 'Back foot on a chair, lean slightly forward to hit the glute.'),
    Exercise(id: 'sumo_squat', name: 'Sumo squats', sets: 3, reps: 15,
        tip: 'Wide stance, toes out, sit deep and squeeze up.'),
    Exercise(id: 'sl_rdl', name: 'Single-leg RDL', sets: 3, reps: 10, perLeg: true,
        tip: 'Hinge at the hip, soft knee, flat back.'),
    Exercise(id: 'donkey_kick', name: 'Donkey kicks', sets: 3, reps: 15, perLeg: true,
        tip: 'Kick your heel up to the ceiling without arching your back.'),
    Exercise(id: 'fire_hydrant', name: 'Fire hydrants', sets: 3, reps: 15, perLeg: true,
        tip: 'Lift the knee to the side, keep your hips level.'),
  ],
);

const sessions = {'A': sessionA, 'B': sessionB};
