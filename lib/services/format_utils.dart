/// Menampilkan jumlah bahan: 300.0 -> "300", 33.3 -> "33,3", 0.25 -> "0,25".
String formatAmount(double amount) {
  if (amount == amount.roundToDouble()) return amount.toInt().toString();
  return amount.toString().replaceAll('.', ',');
}
