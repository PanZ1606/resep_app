import '../models/recipe.dart';

/// Mencari resep berdasarkan nama resep atau nama bahan
/// (tanpa membedakan huruf besar/kecil). Query kosong = semua resep.
List<Recipe> searchRecipes(List<Recipe> recipes, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return recipes;
  return recipes.where((r) {
    final inName = r.name.toLowerCase().contains(q);
    final inIngredients =
        r.ingredients.any((i) => i.name.toLowerCase().contains(q));
    return inName || inIngredients;
  }).toList();
}
