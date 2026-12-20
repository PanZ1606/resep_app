import 'package:flutter_test/flutter_test.dart';
import 'package:resep_app/models/ingredient.dart';
import 'package:resep_app/models/recipe.dart';
import 'package:resep_app/services/recipe_search.dart';

void main() {
  const recipes = [
    Recipe(name: 'Nasi Goreng', portions: 2, ingredients: [
      Ingredient(name: 'nasi', amount: 300, unit: 'gram'),
      Ingredient(name: 'telur', amount: 2, unit: 'butir'),
    ]),
    Recipe(name: 'Pancake', portions: 4, ingredients: [
      Ingredient(name: 'tepung', amount: 200, unit: 'gram'),
      Ingredient(name: 'Telur', amount: 1, unit: 'butir'),
    ]),
  ];

  test('cari berdasarkan nama resep', () {
    expect(searchRecipes(recipes, 'goreng').single.name, 'Nasi Goreng');
  });

  test('cari berdasarkan nama bahan tanpa membedakan huruf besar/kecil', () {
    expect(searchRecipes(recipes, 'TELUR').length, 2);
    expect(searchRecipes(recipes, 'tepung').single.name, 'Pancake');
  });

  test('query kosong mengembalikan semua resep', () {
    expect(searchRecipes(recipes, '  ').length, 2);
  });

  test('tidak ada yang cocok mengembalikan daftar kosong', () {
    expect(searchRecipes(recipes, 'rendang'), isEmpty);
  });
}
