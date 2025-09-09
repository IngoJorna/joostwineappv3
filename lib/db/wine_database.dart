
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// For encryption, you would use sqlcipher or a plugin like 'sqflite_sqlcipher'.
// For now, we will note where encryption should be added.

class User {
  final int? userId;
  final String username;
  final String password; // Store hashed password only

  User({this.userId, required this.username, required this.password});

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'username': username,
      'password': password,
    };
  }

  static User fromMap(Map<String, dynamic> map) {
    return User(
      userId: map['userId'],
      username: map['username'],
      password: map['password'],
    );
  }
}

class Wine {
  final int? id;
  final int userId;
  final String name;
  final int year;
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

  Wine({
    this.id,
    required this.userId,
    required this.name,
    required this.year,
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
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'year': year,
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
    };
  }

  static Wine fromMap(Map<String, dynamic> map) {
    return Wine(
      id: map['id'],
      userId: map['userId'],
      name: map['name'],
      year: map['year'],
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
    );
  }
}

class WineDatabase {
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
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            userId INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL,
            password TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE wines(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER NOT NULL,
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
            FOREIGN KEY(userId) REFERENCES users(userId)
          )
        ''');
      },
    );
  }

  // User methods
  static Future<int> insertUser(User user) async {
    try {
      final db = await database;
      return await db.insert('users', user.toMap());
    } catch (e) {
      print('Error inserting user: $e');
      return -1;
    }
  }

  static Future<User?> getUserByUsername(String username) async {
    try {
      final db = await database;
      final maps = await db.query('users', where: 'username = ?', whereArgs: [username]);
      if (maps.isNotEmpty) {
        return User.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting user by username: $e');
      return null;
    }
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

  static Future<List<Wine>> getWines(int userId) async {
    try {
      final db = await database;
      final maps = await db.query('wines', where: 'userId = ?', whereArgs: [userId]);
      return maps.map((map) => Wine.fromMap(map)).toList();
    } catch (e) {
      print('Error getting wines: $e');
      return [];
    }
  }
}