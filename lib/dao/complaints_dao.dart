import 'package:conecta_voz/database/db.dart';
import 'package:conecta_voz/model/complaint_model.dart';
import 'package:sqflite/sqflite.dart';

Future<int> insertComplaint(Complaint complaint) async {
  final Database db = await getDatabase();
  return db.insert(
    "complaints",
    complaint.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

Future<List<Map>> findAll() async {
  final Database db = await getDatabase();
  return db.query("complaints");
}

Future<int> deleteByTitle(String title) async {
  final Database db = await getDatabase();
  return db.delete('complaints', where: 'title = ?', whereArgs: [title]);
}

Future<void> updateComplaint(Complaint complaint) async {
  final db = await getDatabase();

  await db.update(
    'complaints',
    complaint.toMap(),
    where: 'title = ?',
    whereArgs: [complaint.title],
  );
}
