import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'weight_chart.dart';
import 'weight_cubit.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _range = 30; // days, 0 = all

  @override
  Widget build(BuildContext context) {
    final points = context.watch<WeightCubit>().state;
    final avg = movingAverage(points);

    final cutoff = DateTime.now().subtract(Duration(days: _range));
    final visible = <WeightPoint>[];
    final visibleAvg = <double>[];
    for (var i = 0; i < points.length; i++) {
      if (_range == 0 || !points[i].day.isBefore(DateTime(cutoff.year, cutoff.month, cutoff.day))) {
        visible.add(points[i]);
        visibleAvg.add(avg[i]);
      }
    }

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Progress', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            ),
            FilledButton.icon(
              onPressed: () => showWeightDialog(context),
              style: FilledButton.styleFrom(
                backgroundColor: Peach.accent,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Weight', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (points.isEmpty)
          const EmptyCard(
            emoji: '⚖️',
            title: 'No weigh-ins yet',
            subtitle: 'Weigh yourself in the morning, 2–3 times a week, and log it here',
          )
        else ...[
          _CurrentCard(points: points, avg: avg),
          const SizedBox(height: 12),
          PeachCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('Weight trend', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    ),
                    PillToggle<int>(
                      options: const {7: '1W', 30: '1M', 0: 'All'},
                      value: _range,
                      onChanged: (v) => setState(() => _range = v),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 200,
                  child: visible.isEmpty
                      ? Center(child: Text('No weigh-ins in this range', style: TextStyle(color: context.muted)))
                      : WeightChart(points: visible, averages: visibleAvg),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _legendDot(),
                    const SizedBox(width: 6),
                    Text('weigh-in', style: TextStyle(fontSize: 12, color: context.muted, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 16),
                    Container(width: 16, height: 3, color: Peach.accent),
                    const SizedBox(width: 6),
                    Text('7-day average', style: TextStyle(fontSize: 12, color: context.muted, fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionTitle('Weigh-ins'),
          const SizedBox(height: 10),
          PeachCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (final p in points.reversed.take(30))
                  Row(
                    children: [
                      Expanded(
                        child: Text(prettyDay(p.day), style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      Text('${n1(p.kg)} kg', style: const TextStyle(fontWeight: FontWeight.w900)),
                      IconButton(
                        tooltip: 'Delete',
                        onPressed: () => context.read<WeightCubit>().remove(p.day),
                        icon: Icon(Icons.close_rounded, size: 18, color: context.muted),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _legendDot() => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Peach.accent, width: 2),
        ),
      );
}

class _CurrentCard extends StatelessWidget {
  const _CurrentCard({required this.points, required this.avg});

  final List<WeightPoint> points;
  final List<double> avg;

  @override
  Widget build(BuildContext context) {
    final change = points.last.kg - points.first.kg;
    final up = change >= 0;
    return PeachCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Current', style: TextStyle(color: context.muted, fontWeight: FontWeight.w700)),
                Text('${n1(points.last.kg)} kg',
                    style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
                Text('7-day avg ${n1(avg.last)} kg',
                    style: TextStyle(color: context.muted, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (up ? Peach.green : Peach.accent).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${up ? '+' : ''}${n1(change)} kg',
                  style: TextStyle(
                    color: up ? Peach.green : Peach.accent,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text('since ${shortDay(points.first.day)}',
                  style: TextStyle(fontSize: 12, color: context.muted, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> showWeightDialog(BuildContext context) async {
  final cubit = context.read<WeightCubit>();
  final ctrl = TextEditingController();
  final kg = await showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Today\'s weight', style: TextStyle(fontWeight: FontWeight.w900)),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: peachInput(ctx, label: 'Weight', suffix: 'kg'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Peach.accent, foregroundColor: Colors.white),
          onPressed: () {
            final v = double.tryParse(ctrl.text.trim().replaceAll(',', '.'));
            if (v != null && v > 20 && v < 300) Navigator.of(ctx).pop(v);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
  if (kg != null) await cubit.add(DateTime.now(), kg);
}
