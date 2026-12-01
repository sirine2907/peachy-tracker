import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../settings/settings_cubit.dart';
import '../settings/settings_screen.dart';
import 'food_cubit.dart';
import 'food_entry.dart';
import 'food_sheet.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final _note = TextEditingController();
  Timer? _tick;
  String _noteDay = '';

  @override
  void initState() {
    super.initState();
    _syncNote();
    // Refresh every minute so the gap banner and the date stay current.
    _tick = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      _syncNote();
      setState(() {});
    });
  }

  void _syncNote() {
    final now = DateTime.now();
    final k = dayKey(now);
    if (_noteDay == k) return;
    _noteDay = k;
    _note.text = context.read<NotesCubit>().noteFor(now);
  }

  @override
  void dispose() {
    _tick?.cancel();
    _note.dispose();
    super.dispose();
  }

  String? _gapMessage(DateTime now, List<FoodEntry> today) {
    if (now.hour < 8 || now.hour >= 22) return null;
    if (today.isEmpty) {
      return now.hour >= 10 ? 'Nothing logged today yet. Breakfast time? 🍳' : null;
    }
    final diff = now.difference(today.last.time);
    if (diff.inMinutes < 240) return null;
    return '${diff.inHours}h ${diff.inMinutes % 60}m since your last bite. Snack time? 🍌';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final food = context.watch<FoodCubit>().state;
    final targets = context.watch<SettingsCubit>().state.targets;
    final entries = food.forDay(now);
    final eaten = Macros.sum(entries);
    final gap = _gapMessage(now, entries);

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${greeting(now)},',
                      style: TextStyle(color: context.muted, fontWeight: FontWeight.w700, fontSize: 15)),
                  const Text('$kUserName 🍑',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
            CircleIconButton(
              icon: Icons.settings_rounded,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(prettyDay(now), style: TextStyle(color: context.muted, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        if (gap != null) ...[
          _GapBanner(message: gap),
          const SizedBox(height: 14),
        ],
        _CalorieHero(eaten: eaten, targets: targets),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MacroCard(
                label: 'Protein',
                eaten: eaten.protein,
                target: targets.protein,
                color: Peach.protein,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MacroCard(
                label: 'Carbs',
                eaten: eaten.carbs,
                target: targets.carbs,
                color: Peach.carbs,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MacroCard(
                label: 'Fat',
                eaten: eaten.fat,
                target: targets.fat,
                color: Peach.fat,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionTitle(
          'Today\'s meals',
          trailing: Text('${entries.length} logged',
              style: TextStyle(color: context.muted, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 10),
        if (entries.isEmpty)
          const EmptyCard(
            emoji: '🍽️',
            title: 'Nothing logged yet',
            subtitle: 'Tap the + button to add your first bite',
          )
        else
          FoodTimeline(entries: entries),
        const SizedBox(height: 24),
        const SectionTitle('Today\'s note'),
        const SizedBox(height: 10),
        TextField(
          controller: _note,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (v) => context.read<NotesCubit>().setNote(DateTime.now(), v),
          decoration: peachInput(context, hint: 'How did today go? Hungry, tired, proud…'),
        ),
      ],
    );
  }
}

class _GapBanner extends StatelessWidget {
  const _GapBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.isDark ? Peach.accent.withValues(alpha: 0.18) : Peach.soft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Text('👀', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _CalorieHero extends StatelessWidget {
  const _CalorieHero({required this.eaten, required this.targets});

  final Macros eaten;
  final Macros targets;

  @override
  Widget build(BuildContext context) {
    final left = targets.kcal - eaten.kcal;
    final reached = targets.kcal > 0 && left <= 0;
    final progress = targets.kcal <= 0 ? 0.0 : eaten.kcal / targets.kcal;
    final color = reached ? Peach.green : Peach.accent;

    return PeachCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Ring(
            progress: progress,
            color: color,
            size: 138,
            stroke: 14,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(n0(eaten.kcal), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                Text('kcal eaten', style: TextStyle(fontSize: 12, color: context.muted, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBadge(
                  icon: reached ? Icons.celebration_rounded : Icons.local_fire_department_rounded,
                  color: color,
                ),
                const SizedBox(height: 10),
                Text(
                  reached ? 'Goal reached!' : '${n0(left)} kcal',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: reached ? Peach.green : null),
                ),
                Text(
                  reached ? '+${n0(-left)} kcal bonus 🎉' : 'left to eat today',
                  style: TextStyle(color: context.muted, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Text(
                  'Goal ${n0(targets.kcal)} kcal',
                  style: TextStyle(fontSize: 12, color: context.muted, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroCard extends StatelessWidget {
  const _MacroCard({
    required this.label,
    required this.eaten,
    required this.target,
    required this.color,
  });

  final String label;
  final double eaten;
  final double target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final left = target - eaten;
    final done = target > 0 && left <= 0;
    return PeachCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            done ? '✓' : '${n0(left)} g',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: done ? Peach.green : null),
          ),
          Text(done ? 'done' : 'left',
              style: TextStyle(fontSize: 11, color: context.muted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SoftBar(value: target <= 0 ? 0 : eaten / target, color: done ? Peach.green : color),
          const SizedBox(height: 4),
          Text('${n0(eaten)}/${n0(target)} g',
              style: TextStyle(fontSize: 11, color: context.muted, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Meals listed by time. Tap one to edit or delete it.
class FoodTimeline extends StatelessWidget {
  const FoodTimeline({super.key, required this.entries});

  final List<FoodEntry> entries;

  @override
  Widget build(BuildContext context) {
    return PeachCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showFoodSheet(context, existing: entries[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      child: Text(hhmm(entries[i].time),
                          style: TextStyle(color: context.muted, fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(color: Peach.accent, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entries[i].name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text(macroLine(entries[i]),
                              style: TextStyle(fontSize: 12, color: context.muted, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${n0(entries[i].kcal)} kcal',
                        style: const TextStyle(fontWeight: FontWeight.w900, color: Peach.accent)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
