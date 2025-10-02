


import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../core/services/search_query_parser.dart';


class Wine {
  final int? id;
  final String name;
  final int? year;
  final double price;
  final String kind;
  final String type;
  final String winery;
  final String grape;
  final String region;
  final String country;
  final String storage;
  final int amount;
  final String comment;
  final String? imageFront;
  final String? imageBack;
  final String? shop;
  final String? qualification;
  final double? size;
  final int? shelfLifeStart; // year
  final int? shelfLifeEnd;   // year

  Wine({
    this.id,
    required this.name,
    this.year,
    required this.price,
    required this.kind,
    required this.type,
    required this.winery,
    required this.grape,
    required this.region,
    required this.country,
    required this.storage,
    required this.amount,
    required this.comment,
    this.imageFront,
    this.imageBack,
    this.shop,
    this.qualification,
    this.size,
    this.shelfLifeStart,
    this.shelfLifeEnd,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'year': year ?? 0,
      'price': price,
      'kind': kind,
      'type': type,
      'winery': winery,
      'grape': grape,
      'region': region,
      'country': country,
      'storage': storage,
      'amount': amount,
      'comment': comment,
      'imageFront': imageFront,
      'imageBack': imageBack,
      'shop': shop,
      'qualification': qualification,
      'size': size,
      'shelfLifeStart': shelfLifeStart,
      'shelfLifeEnd': shelfLifeEnd,
    };
  }

  factory Wine.fromMap(Map<String, dynamic> map) {
    return Wine(
      id: map['id'],
      name: map['name'],
      year: map['year'] == null ? null : (map['year'] is int ? map['year'] : int.tryParse(map['year'].toString())),
      price: map['price'],
      kind: map['kind'],
      type: map['type'],
      winery: map['winery'],
      grape: map['grape'],
      region: map['region'],
      country: map['country'],
      storage: map['storage'],
      amount: map['amount'] ?? 1,
      comment: map['comment'] ?? '',
      imageFront: map['imageFront'],
      imageBack: map['imageBack'],
      shop: map['shop'],
      qualification: map['qualification'],
      size: map['size'] != null ? (map['size'] is double ? map['size'] : double.tryParse(map['size'].toString())) : null,
      shelfLifeStart: map['shelfLifeStart'] != null ? int.tryParse(map['shelfLifeStart'].toString()) : null,
      shelfLifeEnd: map['shelfLifeEnd'] != null ? int.tryParse(map['shelfLifeEnd'].toString()) : null,
    );
  }
}

class WineDatabase {
  /// Clears all wines from the database
  static Future<void> clearAllWines() async {
    try {
      final db = await database;
      await db.delete('wines');
    } catch (e) {
      print('Error clearing wines: $e');
      rethrow;
    }
  }
    /// Checks if the CSV header is compatible with the Wine fields
    static bool isCsvHeaderCompatible(List<dynamic> header) {
      const requiredFields = [
        'name', 'year', 'price', 'kind', 'type', 'winery', 'grape',
        'region', 'country', 'storage', 'amount', 'comment', 'imageFront', 'imageBack'
      ];
      // Allow any order and extra columns, just require all needed fields
      final headerSet = header.map((e) => e.toString().trim().toLowerCase()).toSet();
      return requiredFields.every((field) => headerSet.contains(field.toLowerCase()));
    }

    /// Bulk insert wines, returns the number of successfully inserted rows
    static Future<int> insertWinesBulk(List<Wine> wines) async {
      int count = 0;
      final db = await database;
      final batch = db.batch();
      for (final wine in wines) {
        batch.insert('wines', wine.toMap());
      }
      try {
        final results = await batch.commit(noResult: false);
        count = results.length;
      } catch (e) {
        print('Error in bulk insert: $e');
      }
      return count;
    }
  static Future<void> deleteWine(int id) async {
    try {
      final db = await database;
      await db.delete('wines', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      print('Error deleting wine: $e');
      rethrow;
    }
  }
  static Future<void> updateWine(Wine wine) async {
    try {
      final db = await database;
      await db.update(
        'wines',
        wine.toMap(),
        where: 'id = ?',
        whereArgs: [wine.id],
      );
    } catch (e) {
      print('Error updating wine: $e');
      rethrow;
    }
  }
  static Future<void> updateWineAmount(Wine wine) async {
    try {
      final db = await database;
      await db.update(
        'wines',
        {'amount': wine.amount},
        where: 'id = ?',
        whereArgs: [wine.id],
      );
    } catch (e) {
      print('Error updating wine amount: $e');
      rethrow;
    }
  }
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wines.db'); // Use sqlcipher for encryption
    return _database!;
  }

  static Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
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
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE wines ADD COLUMN shop TEXT;');
          await db.execute('ALTER TABLE wines ADD COLUMN qualification TEXT;');
          await db.execute('ALTER TABLE wines ADD COLUMN size REAL;');
          await db.execute('ALTER TABLE wines ADD COLUMN shelfLifeStart TEXT;');
          await db.execute('ALTER TABLE wines ADD COLUMN shelfLifeEnd TEXT;');
        }
      },
    );
  }



  // Wine methods
  static Future<int> insertWine(Wine wine) async {
    try {
      final db = await database;
      return await db.insert('wines', wine.toMap());
    } catch (e) {
      print('Error inserting wine: $e');
      return -1;
    }
  }

  static Future<List<Wine>> getWines() async {
    try {
      final db = await database;
      final maps = await db.query('wines');
      return maps.map((map) => Wine.fromMap(map)).toList();
    } catch (e) {
      print('Error getting wines: $e');
      return [];
    }
  }

  static Future<List<Wine>> searchWines(String query) async {
    final parsed = SearchQueryParser.parse(query);
    final db = await database;
    final maps = await db.query('wines');
    List<Wine> wines = maps.map((map) => Wine.fromMap(map)).toList();

    bool wineContains(Wine wine, String term) {
      return [
        wine.name,
        wine.year.toString(),
        wine.kind,
        wine.type,
        wine.winery,
        wine.grape,
        wine.region,
        wine.country,
        wine.storage,
        wine.comment,
        wine.shop ?? '',
        wine.qualification ?? '',
      ].any((field) => field.toLowerCase().contains(term));
    }

    bool matches(Wine wine) {
      // All include terms must match at least one field
      for (final inc in parsed.include) {
        if (!wineContains(wine, inc)) {
          return false;
        }
      }
      // No exclude term may match any field
      for (final exc in parsed.exclude) {
        if (wineContains(wine, exc)) {
          return false;
        }
      }
      return true;
    }

    return wines.where(matches).toList();
  }


}