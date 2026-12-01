class Macros {
  const Macros({this.kcal = 0, this.protein = 0, this.carbs = 0, this.fat = 0});

  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  Macros operator +(Macros o) => Macros(
        kcal: kcal + o.kcal,
        protein: protein + o.protein,
        carbs: carbs + o.carbs,
        fat: fat + o.fat,
      );

  static Macros sum(Iterable<FoodEntry> items) =>
      items.fold(const Macros(), (acc, e) => acc + e.macros);
}

class FoodEntry {
  const FoodEntry({
    required this.id,
    required this.time,
    required this.name,
    this.grams = 0,
    this.kcal = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
  });

  final String id;
  final DateTime time;
  final String name;
  final double grams;
  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  Macros get macros => Macros(kcal: kcal, protein: protein, carbs: carbs, fat: fat);

  Map<String, dynamic> toMap() => {
        'id': id,
        'time': time.toIso8601String(),
        'name': name,
        'grams': grams,
        'kcal': kcal,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
      };

  factory FoodEntry.fromMap(Map<String, dynamic> m) => FoodEntry(
        id: m['id'] as String,
        time: DateTime.parse(m['time'] as String),
        name: m['name'] as String,
        grams: (m['grams'] as num? ?? 0).toDouble(),
        kcal: (m['kcal'] as num? ?? 0).toDouble(),
        protein: (m['protein'] as num? ?? 0).toDouble(),
        carbs: (m['carbs'] as num? ?? 0).toDouble(),
        fat: (m['fat'] as num? ?? 0).toDouble(),
      );
}
