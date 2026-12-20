import '../models/ingredient.dart';

/// Jumlah baru = jumlah asli x (porsi baru / porsi asli),
/// dibulatkan 1 angka di belakang koma.
double scaleAmount(double amount, int basePortions, int newPortions) {
  if (basePortions <= 0) {
    throw ArgumentError.value(basePortions, 'basePortions', 'Harus lebih dari 0');
  }
  if (newPortions <= 0) {
    throw ArgumentError.value(newPortions, 'newPortions', 'Harus lebih dari 0');
  }
  final result = amount * (newPortions / basePortions);
  return double.parse(result.toStringAsFixed(1));
}

/// Menyesuaikan semua bahan ke jumlah porsi baru (data asli tidak diubah).
List<Ingredient> scaleIngredients(
  List<Ingredient> ingredients,
  int basePortions,
  int newPortions,
) {
  return ingredients
      .map((i) => i.copyWith(
            amount: scaleAmount(i.amount, basePortions, newPortions),
          ))
      .toList();
}
