import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../food/food_cubit.dart';
import '../food/food_entry.dart';
import '../food/today_screen.dart';
import '../settings/settings_cubit.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final food = context.watch<FoodCubit>().state;
    final notes = context.watch<NotesCubit>().state;
    final targets = context.watch<SettingsCubit>().state.targets;

    final keys = {...food.dayKeys(), ...notes.keys}.toList()
      ..sort((a, b) => b.compareTo(a));

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        const Text('History', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        if (keys.isEmpty)
          const EmptyCard(
            emoji: '📅',
            title: 'No days yet',
            subtitle: 'Your days will show up here once you log food',
          ),
        for (final k in keys) ...[
          _DayCard(
            day: dayFromKey(k),
            totals: food.totalsFor(dayFromKey(k)),
            count: food.forDay(dayFromKey(k)).length,
            target: targets.kcal,
            note: notes[k] ?? '',
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.totals,
    required this.count,
    required this.target,
    required this.note,
  });

  final DateTime day;
  final Macros totals;
  final int count;
  final double target;
  final String note;

  @override
  Widget build(BuildContext context) {
    final reached = target > 0 && totals.kcal >= target;
    final isToday = sameDay(day, DateTime.now());
    return PeachCard(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: context.colors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        builder: (_) => DaySheet(day: day),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(isToday ? 'Today' : prettyDay(day),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              const Spacer(),
              if (reached) const Icon(Icons.check_circle_rounded, color: Peach.green),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(n0(totals.kcal), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              Text(' / ${n0(target)} kcal',
                  style: TextStyle(color: context.muted, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          SoftBar(
            value: target <= 0 ? 0 : totals.kcal / target,
            color: reached ? Peach.green : Peach.accent,
          ),
          const SizedBox(height: 8),
          Text(
            'P ${n0(totals.protein)} · C ${n0(totals.carbs)} · F ${n0(totals.fat)} · $count item${count == 1 ? '' : 's'}',
            style: TextStyle(fontSize: 12, color: context.muted, fontWeight: FontWeight.w700),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('“$note”',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontStyle: FontStyle.italic, color: context.muted)),
          ],
        ],
      ),
    );
  }
}

/// Full detail of one day: meals (tap to edit) and the note.
class DaySheet extends StatelessWidget {
  const DaySheet({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<FoodCubit>().state.forDay(day);
    final note = context.watch<NotesCubit>().noteFor(day);
    final totals = Macros.sum(entries);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(prettyDay(day), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(
            '${n0(totals.kcal)} kcal · P ${n0(totals.protein)} · C ${n0(totals.carbs)} · F ${n0(totals.fat)}',
            style: TextStyle(color: context.muted, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          if (entries.isEmpty)
            const EmptyCard(emoji: '🍽️', title: 'No meals', subtitle: 'Nothing was logged this day')
          else
            FoodTimeline(entries: entries),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 16),
            const SectionTitle('Note'),
            const SizedBox(height: 8),
            PeachCard(child: Text(note)),
          ],
        ],
      ),
    );
  }
}
