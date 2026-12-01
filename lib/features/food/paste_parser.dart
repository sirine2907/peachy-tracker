import 'food_entry.dart';

/// Prompt to send to Claude together with the plate photo.
const claudePrompt =
    'Estimate the food in this photo (the weight is shown on the kitchen scale). '
    'Reply ONLY with one line per food and no other text, in this format: '
    'name | grams | kcal | protein | carbs | fat';

final _number = RegExp(r'\d+(?:[.,]\d+)?');

double? _num(String s) {
  final m = _number.firstMatch(s);
  if (m == null) return null;
  return double.tryParse(m.group(0)!.replaceAll(',', '.'));
}

/// Turns Claude's reply into food entries.
///
/// Accepts `name | grams | kcal | protein | carbs | fat` lines (carbs and fat
/// optional), ignores any other text, markdown table borders, header rows and
/// units like "g" or "kcal".
List<FoodEntry> parseClaude(String text, {DateTime? time}) {
  final now = time ?? DateTime.now();
  final out = <FoodEntry>[];
  var i = 0;
  for (final raw in text.split('\n')) {
    var line = raw.trim().replaceAll('`', '');
    if (!line.contains('|')) continue;
    if (line.startsWith('|')) line = line.substring(1);
    if (line.endsWith('|')) line = line.substring(0, line.length - 1);

    final p = line.split('|').map((s) => s.trim()).toList();
    if (p.length < 4) continue;

    final name = p[0].replaceAll('*', '').trim();
    final kcal = _num(p[2]);
    if (name.isEmpty || kcal == null) continue; // header or separator row

    out.add(FoodEntry(
      id: '${now.microsecondsSinceEpoch}_${i++}',
      time: now,
      name: name,
      grams: _num(p[1]) ?? 0,
      kcal: kcal,
      protein: _num(p[3]) ?? 0,
      carbs: p.length > 4 ? _num(p[4]) ?? 0 : 0,
      fat: p.length > 5 ? _num(p[5]) ?? 0 : 0,
    ));
  }
  return out;
}
