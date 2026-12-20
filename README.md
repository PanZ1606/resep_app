# Buku Resep dan Daftar Belanja

Aplikasi Flutter untuk menyimpan resep dan membuat daftar belanja dari beberapa resep sekaligus.

## Cara menjalankan

1. Buka folder ini di VS Code (terminal di folder yang sama dengan `pubspec.yaml`).
2. Buat folder platform (android, ios, dll.) yang belum ada:
   ```
   flutter create --project-name resep_app .
   ```
   Setelah itu **hapus** `test/widget_test.dart` jika muncul (bawaan Flutter, tidak dipakai).
   Pastikan `lib/main.dart` masih berisi `ResepApp` (bukan contoh counter bawaan).
3. Ambil dependensi:
   ```
   flutter pub get
   ```
4. Periksa kode dan jalankan unit test:
   ```
   flutter analyze
   flutter test
   ```
5. Jalankan di emulator Android/iOS atau HP asli:
   ```
   flutter run
   ```

## Menjalankan di web (Chrome)

SQLite di web memakai WebAssembly, jadi perlu satu langkah tambahan (butuh internet):

```
flutter pub add sqflite_common_ffi_web
dart run sqflite_common_ffi_web:setup
flutter run -d chrome
```

Perintah `setup` mengunduh `sqlite3.wasm` dan `sqflite_sw.js` ke folder `web/`.
Data tersimpan di browser (IndexedDB), tetap ada setelah halaman di-refresh,
tetapi hilang jika data situs dihapus. Jangan buka aplikasi di dua tab sekaligus.

## Struktur

```
lib/
  models/      ingredient, recipe, shopping_item (fromMap/toMap)
  services/    database_service (sqflite), recipe_scaler, shopping_merger,
               recipe_search, validators, format_utils
  providers/   recipe_provider, shopping_provider (Provider)
  screens/     daftar resep, form resep, detail resep,
               pilih resep belanja, daftar belanja
  widgets/     recipe_card, state_views (loading/kosong/error)
test/          unit test logika bisnis
```

## Aturan bisnis

- Jumlah bahan = jumlah asli x (porsi baru / porsi asli), dibulatkan 1 angka desimal.
- Gabung bahan: nama dan satuan sama dijumlahkan (nama tidak membedakan huruf besar/kecil);
  nama sama dengan satuan berbeda tetap terpisah.
