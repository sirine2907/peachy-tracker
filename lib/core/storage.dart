import 'package:hive_ce_flutter/hive_flutter.dart';

/// All data is stored locally (IndexedDB in the browser) as plain maps,
/// so no Hive adapters or code generation are needed.
class Boxes {
  static const food = 'food';
  static const notes = 'notes';
  static const sets = 'sets';
  static const sessions = 'sessions';
  static const weights = 'weights';
  static const settings = 'settings';

  static const all = [food, notes, sets, sessions, weights, settings];

  static Future<void> init() async {
    await Hive.initFlutter();
    for (final name in all) {
      await Hive.openBox(name);
    }
  }

  static Box box(String name) => Hive.box(name);
}
