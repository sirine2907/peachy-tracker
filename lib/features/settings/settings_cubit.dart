import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';

import '../../core/storage.dart';
import '../food/food_entry.dart';

class SettingsState {
  const SettingsState({required this.targets, required this.dark});

  final Macros targets;
  final bool dark;
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(_load());

  static Box get _box => Boxes.box(Boxes.settings);

  static double _d(String key, double fallback) =>
      (_box.get(key, defaultValue: fallback) as num).toDouble();

  static SettingsState _load() => SettingsState(
        targets: Macros(
          kcal: _d('t_kcal', 2200),
          protein: _d('t_protein', 75),
          carbs: _d('t_carbs', 300),
          fat: _d('t_fat', 70),
        ),
        dark: _box.get('dark', defaultValue: false) as bool,
      );

  Future<void> setTargets(Macros t) async {
    await _box.putAll({
      't_kcal': t.kcal,
      't_protein': t.protein,
      't_carbs': t.carbs,
      't_fat': t.fat,
    });
    emit(SettingsState(targets: t, dark: state.dark));
  }

  Future<void> setDark(bool value) async {
    await _box.put('dark', value);
    emit(SettingsState(targets: state.targets, dark: value));
  }

  /// Returns true only the first time it's called on a given day.
  Future<bool> markCelebrated(String dayKey) async {
    if (_box.get('celebrated') == dayKey) return false;
    await _box.put('celebrated', dayKey);
    return true;
  }
}
