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

Future<List<Complaint>> getAllComplaints() async {
  final Database db = await getDatabase();

  final List<Map<String, dynamic>> maps = await db.query('complaints');

  return List.generate(maps.length, (i) {
    return Complaint(
      title: maps[i]['title'],
      description: maps[i]['description'],
      lat: maps[i]['lat'],
      lon: maps[i]['lon'],
    );
  });
}
