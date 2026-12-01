import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';

import '../../core/format.dart';
import '../../core/storage.dart';

class WeightPoint {
  const WeightPoint(this.day, this.kg);

  final DateTime day;
  final double kg;
}

/// One weigh-in per day, oldest first.
class WeightCubit extends Cubit<List<WeightPoint>> {
  WeightCubit() : super(_load());

  static Box get _box => Boxes.box(Boxes.weights);

  static List<WeightPoint> _load() {
    final list = [
      for (final k in _box.keys)
        WeightPoint(dayFromKey(k.toString()), (_box.get(k) as num).toDouble()),
    ];
    list.sort((a, b) => a.day.compareTo(b.day));
    return list;
  }

  Future<void> add(DateTime day, double kg) async {
    await _box.put(dayKey(day), kg);
    emit(_load());
  }

  Future<void> remove(DateTime day) async {
    await _box.delete(dayKey(day));
    emit(_load());
  }
}

/// 7-day moving average for each point (that day and the 6 before it).
List<double> movingAverage(List<WeightPoint> points) {
  final result = <double>[];
  for (final p in points) {
    final from = p.day.subtract(const Duration(days: 6));
    final window = points.where((q) => !q.day.isBefore(from) && !q.day.isAfter(p.day)).toList();
    final total = window.fold<double>(0, (s, q) => s + q.kg);
    result.add(total / window.length);
  }
  return result;
}
