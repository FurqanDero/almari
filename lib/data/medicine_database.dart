import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/medicine.dart';

class MedicineDatabase {
  static Database? _db;

  static Future<Database> get db async => _db ??= await openDatabase(
        join(await getDatabasesPath(), 'almari.db'),
        version: 1,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE medicines(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            expiry_date TEXT NOT NULL,
            quantity REAL NOT NULL,
            unit TEXT NOT NULL,
            low_stock_at REAL NOT NULL,
            person TEXT NOT NULL,
            notes TEXT NOT NULL
          )
        '''),
      );

  static Future<List<Medicine>> all() async {
    final rows = await (await db).query('medicines', orderBy: 'expiry_date,name');
    return rows.map(Medicine.fromMap).toList();
  }

  static Future<void> save(Medicine m) async {
    final database = await db;
    if (m.id == null) {
      await database.insert('medicines', m.toMap());
    } else {
      await database.update('medicines', m.toMap(),
          where: 'id = ?', whereArgs: [m.id]);
    }
  }

  static Future<void> delete(int id) async {
    await (await db).delete('medicines', where: 'id = ?', whereArgs: [id]);
  }
}