import 'package:joostwineappv3/data/models/wines.dart';
import 'package:joostwineappv3/data/database/wine_database.dart';
import 'package:joostwineappv3/data/services/search_query_parser.dart';

class WineRepository {
  // CREATE
  static Future<int> insertWine(Wine wine) async {
    try {
      final db = await WineDatabase.database;
      return await db.insert('wines', wine.toMap());
    } catch (e) {
      print('Error inserting wine: $e');
      return -1;
    }
  }

  static Future<int> insertWinesBulk(List<Wine> wines) async {
    int count = 0;
    final db = await WineDatabase.database;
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

  // READ
  static Future<List<Wine>> getWines() async {
    try {
      final db = await WineDatabase.database;
      final maps = await db.query('wines');
      return maps.map((map) => Wine.fromMap(map)).toList();
    } catch (e) {
      print('Error getting wines: $e');
      return [];
    }
  }

  static Future<List<Wine>> searchWines(String query) async {
    try {
      final parsed = SearchQueryParser.parse(query);
      final db = await WineDatabase.database;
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
    } catch (e) {
      print('Error searching wines: $e');
      return [];
    }
  }

  // UPDATE
  static Future<void> updateWine(Wine wine) async {
    try {
      final db = await WineDatabase.database;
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
      final db = await WineDatabase.database;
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

  // DELETE
  static Future<void> deleteWine(int id) async {
    try {
      final db = await WineDatabase.database;
      await db.delete('wines', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      print('Error deleting wine: $e');
      rethrow;
    }
  }

  static Future<void> clearAllWines() async {
    try {
      final db = await WineDatabase.database;
      await db.delete('wines');
    } catch (e) {
      print('Error clearing wines: $e');
      rethrow;
    }
  }

  // UTILITIES
  static bool isCsvHeaderCompatible(List<dynamic> header) {
    const requiredFields = [
      'name', 'year', 'price', 'kind', 'type', 'winery', 'grape',
      'region', 'country', 'storage', 'amount', 'comment', 'imageFront', 'imageBack'
    ];
    final headerSet = header.map((e) => e.toString().trim().toLowerCase()).toSet();
    return requiredFields.every((field) => headerSet.contains(field.toLowerCase()));
  }
}