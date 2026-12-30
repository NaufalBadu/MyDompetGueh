import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Browser menyimpan database lewat SQLite WebAssembly.
void useWebDatabase() => databaseFactory = databaseFactoryFfiWeb;
