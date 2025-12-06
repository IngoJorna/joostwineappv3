import 'package:joostwineappv3/data/models/wines.dart' show Wine;

class WineFormModel {
  String name;
  int? year;
  double price;
  String kind;
  String type;
  String winery;
  String grape;
  String region;
  String country;
  String storage;
  int amount;
  String comment;
  String? imageFrontPath;
  String? imageBackPath;
  String? shop;
  String? qualification;
  double? size;
  int? shelfLifeStart;
  int? shelfLifeEnd;

  WineFormModel({
    this.name = '',
  this.year,
    this.price = 0.0,
    this.kind = '',
    this.type = '',
    this.winery = '',
    this.grape = '',
    this.region = '',
    this.country = '',
    this.storage = '',
    this.amount = 1,
    this.comment = '',
    this.imageFrontPath,
    this.imageBackPath,
    this.shop,
    this.qualification,
    this.size,
  this.shelfLifeStart = null,
  this.shelfLifeEnd = null,
  });

  factory WineFormModel.fromWine(Wine wine) {
    return WineFormModel(
      name: wine.name,
  year: wine.year == 0 ? null : wine.year,
      price: wine.price,
      kind: wine.kind,
      type: wine.type,
      winery: wine.winery,
      grape: wine.grape,
      region: wine.region,
      country: wine.country,
      storage: wine.storage,
      amount: wine.amount,
      comment: wine.comment,
      imageFrontPath: wine.imageFront,
      imageBackPath: wine.imageBack,
      shop: wine.shop,
      qualification: wine.qualification,
      size: wine.size,
  shelfLifeStart: wine.shelfLifeStart,
  shelfLifeEnd: wine.shelfLifeEnd,
    );
  }
}
