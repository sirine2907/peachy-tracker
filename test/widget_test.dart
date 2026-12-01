import 'package:flutter_test/flutter_test.dart';
import 'package:peachy/core/format.dart';
import 'package:peachy/features/food/food_entry.dart';

void main() {
  test('sums macros of food entries', () {
    final t = DateTime(2026, 12, 1, 9);
    final total = Macros.sum([
      FoodEntry(id: '1', time: t, name: 'Eggs', kcal: 150, protein: 12),
      FoodEntry(id: '2', time: t, name: 'Bread', kcal: 250, carbs: 30),
    ]);
    expect(total.kcal, 400);
    expect(total.protein, 12);
    expect(total.carbs, 30);
  });

  test('formats numbers and days', () {
    expect(n0(2200), '2,200');
    expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
  });
}
