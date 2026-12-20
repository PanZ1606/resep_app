// Memilih database factory sesuai platform:
// - Android/iOS: bawaan sqflite (tidak melakukan apa-apa)
// - Web: sqflite_common_ffi_web (SQLite WebAssembly, data di IndexedDB browser)
export 'db_factory_stub.dart'
    if (dart.library.js_interop) 'db_factory_web.dart';
