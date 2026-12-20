import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../models/shopping_item.dart';
import 'recipe_scaler.dart';

String _normalize(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Menjumlahkan bahan dengan nama dan satuan yang sama.
/// Nama dan satuan dibandingkan tanpa membedakan huruf besar/kecil.
/// Nama sama tetapi satuan berbeda tetap menjadi baris terpisah.
/// Urutan mengikuti kemunculan pertama.
List<Ingredient> mergeIngredients(List<Ingredient> items) {
  final merged = <String, Ingredient>{};
  for (final item in items) {
    final name = _normalize(item.name);
    final unit = _normalize(item.unit);
    final key = '$name|$unit';
    final existing = merged[key];
    final total = (existing?.amount ?? 0) + item.amount;
    merged[key] = Ingredient(
      name: name,
      amount: double.parse(total.toStringAsFixed(6)), // buang noise floating point
      unit: unit,
    );
  }
  return merged.values.toList();
}

/// Membuat daftar belanja dari beberapa resep.
/// [portionsById] opsional: porsi yang diinginkan per id resep
/// (jika tidak diisi, dipakai porsi asli resep).
List<ShoppingItem> buildShoppingList(
  List<Recipe> recipes, {
  Map<int, int> portionsById = const {},
}) {
  final all = <Ingredient>[];
  for (final recipe in recipes) {
    final target = portionsById[recipe.id] ?? recipe.portions;
    all.addAll(scaleIngredients(recipe.ingredients, recipe.portions, target));
  }
  return mergeIngredients(all)
      .map((i) => ShoppingItem(name: i.name, amount: i.amount, unit: i.unit))
      .toList();
}
