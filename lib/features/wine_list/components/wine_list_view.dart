import 'package:flutter/material.dart';
import 'wine_card.dart';
import 'package:joostwineappv3/core/constants/color_constants.dart';
import 'package:joostwineappv3/data/models/wines.dart';
import 'package:joostwineappv3/features/wine_details/wine_detail_page.dart';
import 'package:joostwineappv3/data/repositories/wine_repository.dart';

class WineListView extends StatelessWidget {
  final List<Wine> wines;
  final Function(Wine, int) onUpdateAmount;
  final Function() loadWines;

  const WineListView({
    Key? key,
    required this.wines,
    required this.onUpdateAmount,
    required this.loadWines,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.only(top: 0),
      itemCount: wines.length,
      itemBuilder: (context, index) {
        final wine = wines[index];
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: WineCard(
            wine: wine,
            onDecrement: () => onUpdateAmount(wine, wine.amount - 1),
            onIncrement: () => onUpdateAmount(wine, wine.amount + 1),
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => WineDetailPage(wine: wine),
                ),
              );
              await loadWines();
            },
            onDelete: () async {
              if (wine.id != null) {
                await WineRepository.deleteWine(wine.id!);
                await loadWines();
              }
            },
            onArchive: () async {
              await loadWines();
            },
          ),
        );
      },
    );
  }
}
