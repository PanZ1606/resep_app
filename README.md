# Buku Resep dan Daftar Belanja

Aplikasi Flutter untuk menyimpan resep dan membuat daftar belanja dari beberapa resep sekaligus.

| | |
|---|---|
| **Nama** | I Komang Panji Pradnyana |
| **NIM** | 2401020043 |
| **Program Studi** | Teknik Informatika |
| **Kelas** | IF Pagi 2 |

## Fitur

- **Data resep:** nama, jumlah porsi, langkah memasak, dan daftar bahan (nama, jumlah, satuan).
- **Tambah, lihat, ubah, hapus (CRUD)** resep.
- **Ubah jumlah porsi** di halaman detail, dan jumlah bahan otomatis menyesuaikan.
- **Pilih beberapa resep** (beserta porsinya) untuk dibuatkan daftar belanja.
- **Daftar belanja** yang bisa dicentang satu per satu. Status centang tersimpan.
- **Pencarian resep** berdasarkan nama atau bahan.
- **Validasi form** dengan pesan error yang jelas.
- **Tampilan memuat, data kosong, dan error** di setiap layar yang memuat data.

## Aturan bisnis

1. Jumlah bahan = jumlah asli x (porsi baru / porsi asli), dibulatkan 1 angka di belakang koma.
2. Saat menggabungkan resep, bahan dengan nama dan satuan yang sama dijumlahkan.
   Nama dibandingkan tanpa membedakan huruf besar dan kecil.
3. Bahan dengan nama sama tetapi satuan berbeda tetap ditulis terpisah.

Contoh yang sudah dicakup unit test:

- Resep 2 porsi dengan 200 gram tepung, diubah ke 3 porsi: 300 gram.
- Gabung 2 butir telur dan 3 butir Telur: 5 butir telur.
- Gabung 100 gram gula dan 2 sdm gula: tetap 2 baris.

## Teknologi

- Flutter (stable terbaru) dan Dart 3
- State management: **Provider**
- Penyimpanan lokal: **sqflite** (di web memakai `sqflite_common_ffi_web`)
- Navigasi: `Navigator`

## Daftar layar

1. Daftar resep (dengan pencarian)
2. Detail resep (ubah porsi)
3. Form tambah dan ubah resep
4. Pilih resep untuk belanja
5. Daftar belanja

## Struktur folder

```
lib/
  models/      ingredient, recipe, shopping_item (fromMap / toMap)
  services/    database_service, recipe_scaler, shopping_merger,
               recipe_search, validators, format_utils, db_factory
  providers/   recipe_provider, shopping_provider
  screens/     recipe_list, recipe_detail, recipe_form,
               shopping_select, shopping_list
  widgets/     recipe_card, state_views (memuat / kosong / error)
test/          unit test untuk aturan bisnis
```

Aturan bisnis ditulis sebagai fungsi Dart biasa di folder `services/` (tanpa widget),
sehingga bisa diuji terpisah dari tampilan.

## Cara menjalankan

Pastikan Flutter sudah terpasang (`flutter doctor`), lalu buka terminal di folder proyek ini.

### Pertama kali

```bash
flutter create --project-name resep_app .
flutter pub get
flutter pub add sqflite_common_ffi_web
flutter pub run sqflite_common_ffi_web:setup
```

Hapus `test/widget_test.dart` jika muncul (file bawaan Flutter, tidak dipakai).

### Menjalankan di Chrome (web)

```bash
flutter run -d chrome
```

Agar data tetap ada setelah ditutup, gunakan alamat dan port yang selalu sama:

```bash
flutter run -d web-server --web-port 8080
```

lalu buka `http://localhost:8080` di Chrome.

### Menjalankan di Android

Sambungkan HP Android (USB debugging aktif) atau nyalakan emulator, lalu:

```bash
flutter run
```

Jika ada lebih dari satu perangkat, pilih dengan `flutter run -d <id>`
(daftar perangkat: `flutter devices`).

## Menjalankan tes dan analisis kode

```bash
flutter analyze
flutter test
```

Terdapat 19 unit test yang mencakup perubahan porsi, penggabungan bahan,
pencarian, validasi form, dan format angka.

## Catatan

- Di web, data disimpan di browser (IndexedDB). Data tidak saling terhubung dengan
  versi Android, dan hilang jika data situs dihapus.
- Satuan bahan sebaiknya ditulis konsisten (misalnya selalu "gram", bukan "gr")
  agar bahan yang sama bisa digabung di daftar belanja.