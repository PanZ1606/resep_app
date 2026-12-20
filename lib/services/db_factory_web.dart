import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Di web, arahkan sqflite ke implementasi WebAssembly.
void initDatabaseFactory() {
  databaseFactory = databaseFactoryFfiWeb;
}
