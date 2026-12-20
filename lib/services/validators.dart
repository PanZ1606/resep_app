/// Validator siap pakai untuk `TextFormField.validator`.
/// Mengembalikan pesan error, atau null jika valid.

String? validateRequired(String? value, String label) {
  if (value == null || value.trim().isEmpty) {
    return '$label tidak boleh kosong';
  }
  return null;
}

String? validateRecipeName(String? value) {
  final required = validateRequired(value, 'Nama resep');
  if (required != null) return required;
  if (value!.trim().length < 3) return 'Nama resep minimal 3 karakter';
  return null;
}

String? validatePortions(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Jumlah porsi tidak boleh kosong';
  final n = int.tryParse(text);
  if (n == null) return 'Jumlah porsi harus berupa angka bulat';
  if (n < 1 || n > 100) return 'Jumlah porsi harus antara 1 dan 100';
  return null;
}

/// Menerima koma sebagai pemisah desimal (mis. "0,5").
double? parseAmount(String? value) =>
    double.tryParse((value ?? '').trim().replaceAll(',', '.'));

String? validateAmount(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Jumlah bahan tidak boleh kosong';
  }
  final n = parseAmount(value);
  if (n == null) return 'Jumlah bahan harus berupa angka';
  if (n <= 0) return 'Jumlah bahan harus lebih dari 0';
  return null;
}
