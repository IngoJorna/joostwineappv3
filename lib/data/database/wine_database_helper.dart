import 'package:sqflite/sqflite.dart';

class WineDatabaseHelper {
  static Future<void> onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE wines(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        year INTEGER,
        price REAL,
        kind TEXT,
        type TEXT,
        winery TEXT,
        grape TEXT,
        region TEXT,
        country TEXT,
        storage TEXT,
        amount INTEGER DEFAULT 1,
        comment TEXT,
        imageFront TEXT,
        imageBack TEXT,
        shop TEXT,
        qualification TEXT,
        size REAL,
        shelfLifeStart TEXT,
        shelfLifeEnd TEXT
      )
    ''');
  }

  static Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE wines ADD COLUMN shop TEXT;');
      await db.execute('ALTER TABLE wines ADD COLUMN qualification TEXT;');
      await db.execute('ALTER TABLE wines ADD COLUMN size REAL;');
      await db.execute('ALTER TABLE wines ADD COLUMN shelfLifeStart TEXT;');
      await db.execute('ALTER TABLE wines ADD COLUMN shelfLifeEnd TEXT;');
    }
  }
}