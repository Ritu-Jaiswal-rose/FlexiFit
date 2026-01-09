// lib/core/services/database_service.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'flexifit_v4.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE steps(date TEXT PRIMARY KEY, count INTEGER)',
        );
        await db.execute(
          'CREATE TABLE sleep(date TEXT PRIMARY KEY, hours REAL)',
        );
        await db.execute(
          'CREATE TABLE workout(date TEXT PRIMARY KEY, duration REAL)',
        ); // hours
        await db.execute(
          'CREATE TABLE water(date TEXT PRIMARY KEY, liters REAL)',
        );
        await db.execute(
          'CREATE TABLE health_status(date TEXT PRIMARY KEY, physical INTEGER, mental INTEGER)',
        );
      },
    );
  }

  // Generic Upsert
  Future<void> logData(String table, Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Range Query for Charts
  Future<List<Map<String, dynamic>>> getDataRange(
    String table,
    String start,
    String end,
  ) async {
    final db = await database;
    return await db.query(
      table,
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start, end],
      orderBy: 'date ASC',
    );
  }

  // Summary Query for Home Screen Cards
  Future<double> getSumRange(
    String table,
    String column,
    String start,
    String end,
  ) async {
    final db = await database;
    var result = await db.rawQuery(
      'SELECT SUM($column) as total FROM $table WHERE date BETWEEN ? AND ?',
      [start, end],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
}
