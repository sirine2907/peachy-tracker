import 'package:flutter_test/flutter_test.dart';
import 'package:peachy/features/food/paste_parser.dart';

void main() {
  test('parses Claude lines with 6 fields', () {
    final items = parseClaude('''
Couscous poulet | 320 | 520 | 28 | 70 | 14
Chamia bread | 60 g | 250 kcal | 6 | 30 | 12
''');
    expect(items.length, 2);
    expect(items[0].name, 'Couscous poulet');
    expect(items[0].kcal, 520);
    expect(items[1].grams, 60);
    expect(items[1].fat, 12);
  });

  test('skips header rows, table borders and other text', () {
    final items = parseClaude('''
Here is my estimate:
| name | grams | kcal | protein | carbs | fat |
|---|---|---|---|---|---|
| Banana | 120 | 107 | 1,3 | 27 | 0.4 |
''');
    expect(items.length, 1);
    expect(items.first.name, 'Banana');
    expect(items.first.protein, 1.3);
  });
}
