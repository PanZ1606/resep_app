import 'package:flutter_test/flutter_test.dart';
import 'package:resep_app/services/format_utils.dart';

void main() {
  test('bilangan bulat tampil tanpa desimal', () {
    expect(formatAmount(300.0), '300');
  });

  test('desimal tampil dengan koma', () {
    expect(formatAmount(33.3), '33,3');
    expect(formatAmount(0.25), '0,25');
  });
}
