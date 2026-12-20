import 'package:flutter_test/flutter_test.dart';
// Ganti `resep_app` dengan nama paket di pubspec.yaml-mu.
import 'package:resep_app/models/ingredient.dart';
import 'package:resep_app/services/recipe_scaler.dart';

void main() {
  group('scaleAmount', () {
    test('resep 2 porsi 200 gram tepung diubah ke 3 porsi = 300 gram', () {
      expect(scaleAmount(200, 2, 3), 300.0);
    });

    test('hasil dibulatkan 1 angka di belakang koma', () {
      expect(scaleAmount(100, 3, 1), 33.3);
    });

    test('porsi sama tidak mengubah jumlah', () {
      expect(scaleAmount(250, 4, 4), 250.0);
    });

    test('porsi nol atau negatif melempar ArgumentError', () {
      expect(() => scaleAmount(100, 0, 2), throwsArgumentError);
      expect(() => scaleAmount(100, 2, -1), throwsArgumentError);
    });
  });

  test('scaleIngredients tidak mengubah daftar asli', () {
    const original = [Ingredient(name: 'tepung', amount: 200, unit: 'gram')];
    final scaled = scaleIngredients(original, 2, 3);
    expect(scaled.first.amount, 300.0);
    expect(original.first.amount, 200.0);
  });
}
