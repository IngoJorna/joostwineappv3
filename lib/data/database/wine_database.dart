import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'wine_database_helper.dart';

class WineDatabase {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wines.db');
    return _database!;
  }

  static Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: WineDatabaseHelper.onCreate,
      onUpgrade: WineDatabaseHelper.onUpgrade,
    );
  }

  /// Close the database connection
  static Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}