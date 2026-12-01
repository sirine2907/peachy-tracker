import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';

import '../../core/format.dart';
import '../../core/storage.dart';
import 'food_entry.dart';

class FoodState {
  const FoodState(this.entries);

  /// All entries, oldest first.
  final List<FoodEntry> entries;

  List<FoodEntry> forDay(DateTime day) =>
      entries.where((e) => sameDay(e.time, day)).toList();

  Macros totalsFor(DateTime day) => Macros.sum(forDay(day));

  /// Days that have at least one entry, newest first.
  List<String> dayKeys() {
    final keys = entries.map((e) => dayKey(e.time)).toSet().toList();
    keys.sort((a, b) => b.compareTo(a));
    return keys;
  }
}

class FoodCubit extends Cubit<FoodState> {
  FoodCubit() : super(FoodState(_load()));

  static Box get _box => Boxes.box(Boxes.food);

  static List<FoodEntry> _load() {
    final list = _box.values
        .map((v) => FoodEntry.fromMap(Map<String, dynamic>.from(v as Map)))
        .toList();
    list.sort((a, b) => a.time.compareTo(b.time));
    return list;
  }

  Future<void> addAll(List<FoodEntry> items) async {
    for (final e in items) {
      await _box.put(e.id, e.toMap());
    }
    emit(FoodState(_load()));
  }

  Future<void> save(FoodEntry entry) => addAll([entry]);

  Future<void> remove(String id) async {
    await _box.delete(id);
    emit(FoodState(_load()));
  }
}

/// One free-text note per day.
class NotesCubit extends Cubit<Map<String, String>> {
  NotesCubit() : super(_load());

  static Box get _box => Boxes.box(Boxes.notes);

  static Map<String, String> _load() => {
        for (final k in _box.keys) k.toString(): _box.get(k).toString(),
      };

  String noteFor(DateTime day) => state[dayKey(day)] ?? '';

  Future<void> setNote(DateTime day, String text) async {
    final k = dayKey(day);
    if (text.trim().isEmpty) {
      await _box.delete(k);
    } else {
      await _box.put(k, text);
    }
    emit(_load());
  }
}
