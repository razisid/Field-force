import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'task_database.db');
    return await openDatabase(
      path,
      version: 3, // Updated version number
      onCreate: (db, version) async {
        await db.execute(
          "CREATE TABLE tasks(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, isCompleted INTEGER, date TEXT)",
        );
        await db.execute(
          "CREATE TABLE completed_tasks(id INTEGER PRIMARY KEY AUTOINCREMENT, taskName TEXT, shopName TEXT, address TEXT, height REAL, width REAL, floor TEXT, latitude REAL, longitude REAL, images BLOB, distance REAL)",
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute("ALTER TABLE tasks ADD COLUMN date TEXT");
        }
        if (oldVersion < 3) {
          // Add new columns for latitude, longitude, and images
          await db.execute("ALTER TABLE completed_tasks ADD COLUMN latitude REAL");
          await db.execute("ALTER TABLE completed_tasks ADD COLUMN longitude REAL");
          await db.execute("ALTER TABLE completed_tasks ADD COLUMN images BLOB");
        }
      },
    );
  }

  Future<void> insertTask(String name, bool isCompleted, String date) async {
    final db = await database;
    await db.insert(
      'tasks',
      {
        'name': name,
        'isCompleted': isCompleted ? 1 : 0,
        'date': date,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getTasks(bool isCompleted) async {
    final db = await database;
    return await db.query('tasks', where: 'isCompleted = ?', whereArgs: [isCompleted ? 1 : 0]);
  }

  Future<void> insertCompletedTask(String taskName, String shopName, String address, double height, double width, String floor, double latitude, double longitude, Uint8List images, double distance) async {
    final db = await database;
    await db.transaction((txn) async {
      // Insert into completed tasks
      await txn.insert(
        'completed_tasks',
        {
          'taskName': taskName,
          'shopName': shopName,
          'address': address,
          'height': height,
          'width': width,
          'floor': floor,
          'latitude': latitude,
          'longitude': longitude,
          'images': images,
          'distance': distance,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Delete from pending tasks
      await txn.delete(
        'tasks',
        where: 'name = ?',
        whereArgs: [taskName],
      );
    });
  }

  Future<List<Map<String, dynamic>>> getCompletedTasks() async {
    final db = await database;
    return await db.query('completed_tasks');
  }

  Future<void> updateCompletedTask(int id, String shopName, String address, double height, double width, String floor, double latitude, double longitude, Uint8List images, double distance) async {
    final db = await database;
    await db.update(
      'completed_tasks',
      {
        'shopName': shopName,
        'address': address,
        'height': height,
        'width': width,
        'floor': floor,
        'latitude': latitude,
        'longitude': longitude,
        'images': images,
        'distance': distance,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteCompletedTask(int id) async {
    final db = await database;
    await db.delete(
      'completed_tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}