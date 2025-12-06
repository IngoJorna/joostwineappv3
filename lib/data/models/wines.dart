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
  final int? shelfLifeStart;
  final int? shelfLifeEnd;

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