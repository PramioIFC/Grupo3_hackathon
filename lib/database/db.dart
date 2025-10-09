// ignore_for_file: depend_on_referenced_packages

import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> getDatabase() async {
  String caminhoDatabase = join(await getDatabasesPath(), 'complaints.db');
  return openDatabase(
    caminhoDatabase,
    version: 1,
    onCreate: (Database db, int version) async {
      await db.execute(
        "CREATE TABLE complaints(title TEXT, description TEXT, lat REAL, lon REAL, status INTEGER, likes INTEGER, image BLOB)",
      );
    },
    /*onOpen: (Database db) async {
      await db.execute("DELETE FROM complaints");
    },*/
  );
}
