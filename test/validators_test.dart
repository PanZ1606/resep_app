import 'package:flutter_test/flutter_test.dart';
import 'package:resep_app/services/validators.dart';

void main() {
  test('nama resep kosong atau terlalu pendek ditolak', () {
    expect(validateRecipeName(''), isNotNull);
    expect(validateRecipeName('ab'), 'Nama resep minimal 3 karakter');
    expect(validateRecipeName('Soto'), isNull);
  });

  test('porsi harus angka bulat 1-100', () {
    expect(validatePortions('abc'), isNotNull);
    expect(validatePortions('0'), isNotNull);
    expect(validatePortions('101'), isNotNull);
    expect(validatePortions('4'), isNull);
  });

  test('jumlah bahan menerima koma desimal dan menolak nol', () {
    expect(validateAmount('0,5'), isNull);
    expect(parseAmount('0,5'), 0.5);
    expect(validateAmount('0'), 'Jumlah bahan harus lebih dari 0');
    expect(validateAmount('banyak'), 'Jumlah bahan harus berupa angka');
  });
}
