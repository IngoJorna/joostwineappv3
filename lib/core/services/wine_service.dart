import '../../data/db/wine_database.dart';
import '../../data/db/wine_database.dart' show Wine;

class WineService {
  Future<void> insertWine(Wine wine) async {
    await WineDatabase.insertWine(wine);
  }

  Future<void> updateWine(Wine wine) async {
    await WineDatabase.updateWine(wine);
  }

  Future<List<Wine>> searchWines(String query) async {
    return await WineDatabase.searchWines(query);
  }
}
