import 'package:joostwineappv3/data/models/wines.dart';
import 'package:joostwineappv3/data/models/wines.dart' show Wine;
import 'package:joostwineappv3/data/repositories/wine_repository.dart';

class WineService {
  Future<void> insertWine(Wine wine) async {
    await WineRepository.insertWine(wine);
  }

  Future<void> updateWine(Wine wine) async {
    await WineRepository.updateWine(wine);
  }

  Future<List<Wine>> searchWines(String query) async {
    return await WineRepository.searchWines(query);
  }
}
