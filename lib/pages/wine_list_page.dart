import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/wine_database.dart';
import 'wine_detail_page.dart';
import 'add_wine_page.dart';

class WineListPage extends StatefulWidget {
  final int userId;
  const WineListPage({super.key, required this.userId});

  @override
  State<WineListPage> createState() => _WineListPageState();
}

class _WineListPageState extends State<WineListPage> {
  List<Wine> _wines = [];

  @override
  void initState() {
    super.initState();
    _loadWines();
  }

  Future<void> _loadWines() async {
    final wines = await WineDatabase.getWines(widget.userId);
    setState(() {
      _wines = wines;
    });
  }

  Future<void> _addWine() async {
    final wine = Wine(
      userId: widget.userId,
      name: 'New Wine',
      year: 2024,
      price: 0.0,
      kind: 'Red',
      type: 'Standard',
      winery: '',
      grape: '',
      region: '',
      country: '',
      storage: 'Standard',
      amount: 1,
      comment: '',
      imageFront: null,
      imageBack: null,
    );
    await WineDatabase.insertWine(wine);
    await _loadWines();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        itemCount: _wines.length,
        itemBuilder: (context, index) {
          final wine = _wines[index];
          Color iconColor;
          switch (wine.kind.toLowerCase()) {
            case 'white':
              iconColor = Colors.white;
              break;
            case 'rose':
              iconColor = Colors.pinkAccent;
              break;
            case 'red':
            default:
              iconColor = Colors.red;
          }
          return AnimatedContainer(
            duration: Duration(milliseconds: 400 + index * 50),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: Duration(milliseconds: 500 + index * 50),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, (1 - value) * 30),
                    child: child,
                  ),
                );
              },
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                color: const Color(0xFF222222),
                child: SizedBox(
                  height: 90,
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => WineDetailPage(wine: wine),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 12.0),
                                child: Icon(Icons.wine_bar, color: iconColor, size: 40),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    wine.name,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                                  ),
                                  Text(
                                    '${wine.year}',
                                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 16),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove, color: Colors.white),
                            onPressed: () async {
                              if (wine.amount > 0) {
                                final updatedWine = Wine(
                                  id: wine.id,
                                  userId: wine.userId,
                                  name: wine.name,
                                  year: wine.year,
                                  price: wine.price,
                                  kind: wine.kind,
                                  type: wine.type,
                                  winery: wine.winery,
                                  grape: wine.grape,
                                  region: wine.region,
                                  country: wine.country,
                                  storage: wine.storage,
                                  amount: wine.amount - 1,
                                  comment: wine.comment,
                                  imageFront: wine.imageFront,
                                  imageBack: wine.imageBack,
                                );
                                await WineDatabase.updateWineAmount(updatedWine);
                                await _loadWines();
                              }
                            },
                          ),
                          Text(
                            '${wine.amount}',
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add, color: Colors.white),
                            onPressed: () async {
                              final updatedWine = Wine(
                                id: wine.id,
                                userId: wine.userId,
                                name: wine.name,
                                year: wine.year,
                                price: wine.price,
                                kind: wine.kind,
                                type: wine.type,
                                winery: wine.winery,
                                grape: wine.grape,
                                region: wine.region,
                                country: wine.country,
                                storage: wine.storage,
                                amount: wine.amount + 1,
                                comment: wine.comment,
                                imageFront: wine.imageFront,
                                imageBack: wine.imageBack,
                              );
                              await WineDatabase.updateWineAmount(updatedWine);
                              await _loadWines();
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddWinePage(
                userId: widget.userId,
                onWineAdded: _loadWines,
              ),
            ),
          );
        },
        tooltip: 'Add Wine',
        child: const Icon(Icons.add),
      ),
    );
  }
}
