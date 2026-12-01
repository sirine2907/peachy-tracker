import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme.dart';
import 'features/food/celebration.dart';
import 'features/food/food_cubit.dart';
import 'features/food/food_sheet.dart';
import 'features/food/today_screen.dart';
import 'features/history/history_screen.dart';
import 'features/progress/progress_screen.dart';
import 'features/progress/weight_cubit.dart';
import 'features/settings/settings_cubit.dart';
import 'features/workout/workout_cubit.dart';
import 'features/workout/workout_screen.dart';

class PeachyApp extends StatelessWidget {
  const PeachyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SettingsCubit()),
        BlocProvider(create: (_) => FoodCubit()),
        BlocProvider(create: (_) => NotesCubit()),
        BlocProvider(create: (_) => WorkoutCubit()),
        BlocProvider(create: (_) => WeightCubit()),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen: (a, b) => a.dark != b.dark,
        builder: (context, settings) => MaterialApp(
          title: 'Peachy',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: settings.dark ? ThemeMode.dark : ThemeMode.light,
          home: const HomeShell(),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = <Widget>[
    TodayScreen(),
    WorkoutScreen(),
    ProgressScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocListener<FoodCubit, FoodState>(
      // Celebrate the moment today's calories cross the goal.
      listenWhen: (prev, curr) {
        final goal = context.read<SettingsCubit>().state.targets.kcal;
        final now = DateTime.now();
        return goal > 0 && prev.totalsFor(now).kcal < goal && curr.totalsFor(now).kcal >= goal;
      },
      listener: (context, _) => maybeCelebrate(context),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(index: _index, children: _pages),
        ),
        bottomNavigationBar: _BottomBar(
          index: _index,
          onTap: (i) => setState(() => _index = i),
          onAdd: () => showFoodSheet(context),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onTap, required this.onAdd});

  final int index;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  Widget _item(BuildContext context, int i, IconData icon, String label) {
    final selected = i == index;
    final color = selected ? Peach.accent : context.muted;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(i),
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12, 10, 12, 10 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _item(context, 0, Icons.home_rounded, 'Today'),
          _item(context, 1, Icons.fitness_center_rounded, 'Workout'),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: Peach.accent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Peach.accent.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
            ),
          ),
          _item(context, 2, Icons.show_chart_rounded, 'Progress'),
          _item(context, 3, Icons.calendar_month_rounded, 'History'),
        ],
      ),
    );
  }
}
