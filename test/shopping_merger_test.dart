import 'package:flutter_test/flutter_test.dart';
import 'package:resep_app/models/ingredient.dart';
import 'package:resep_app/models/recipe.dart';
import 'package:resep_app/services/shopping_merger.dart';

void main() {
  group('mergeIngredients', () {
    test('gabung 2 butir telur dan 3 butir Telur = 5 butir telur', () {
      final result = mergeIngredients(const [
        Ingredient(name: 'telur', amount: 2, unit: 'butir'),
        Ingredient(name: 'Telur', amount: 3, unit: 'butir'),
      ]);
      expect(result.length, 1);
      expect(result.first.name, 'telur');
      expect(result.first.amount, 5);
      expect(result.first.unit, 'butir');
    });

    test('gula 100 gram dan 2 sdm tetap 2 baris', () {
      final result = mergeIngredients(const [
        Ingredient(name: 'gula', amount: 100, unit: 'gram'),
        Ingredient(name: 'gula', amount: 2, unit: 'sdm'),
      ]);
      expect(result.length, 2);
    });

    test('spasi berlebih dan huruf besar diabaikan', () {
      final result = mergeIngredients(const [
        Ingredient(name: ' Gula  Pasir ', amount: 50, unit: 'Gram'),
        Ingredient(name: 'gula pasir', amount: 50, unit: 'gram'),
      ]);
      expect(result.length, 1);
      expect(result.first.amount, 100);
    });

    test('daftar kosong menghasilkan daftar kosong', () {
      expect(mergeIngredients(const []), isEmpty);
    });
  });

  test('buildShoppingList menyesuaikan porsi lalu menggabungkan bahan', () {
    const a = Recipe(id: 1, name: 'Pancake', portions: 2, ingredients: [
      Ingredient(name: 'tepung', amount: 200, unit: 'gram'),
      Ingredient(name: 'telur', amount: 2, unit: 'butir'),
    ]);
    const b = Recipe(id: 2, name: 'Omelet', portions: 4, ingredients: [
      Ingredient(name: 'Tepung', amount: 100, unit: 'gram'),
      Ingredient(name: 'Telur', amount: 3, unit: 'butir'),
    ]);

    final items = buildShoppingList([a, b], portionsById: {1: 4});

    final tepung = items.firstWhere((i) => i.name == 'tepung');
    final telur = items.firstWhere((i) => i.name == 'telur');
    expect(tepung.amount, 500); // 400 (a x2) + 100
    expect(telur.amount, 7); // 4 (a x2) + 3
    expect(items.every((i) => !i.checked), isTrue);
  });
}
