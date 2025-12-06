
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:share_plus/share_plus.dart';
import 'package:joostwineappv3/data/models/wines.dart';
import 'package:joostwineappv3/features/wine_details/wine_detail_page.dart';
import 'package:joostwineappv3/core/constants/color_constants.dart';
import 'package:joostwineappv3/data/repositories/wine_repository.dart';

class WineCard extends StatelessWidget {
  final Wine wine;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onArchive;

  const WineCard({
    super.key,
    required this.wine,
    required this.onDecrement,
    required this.onIncrement,
    this.onTap,
  this.onDelete,
  this.onArchive,
  });


  @override
  Widget build(BuildContext context) {
    Color iconColor;
    switch (wine.kind.toLowerCase()) {
      case 'white':
        iconColor = AppColors.isDark(context) ? Colors.white : Color(0xFFE0E0E0);
        break;
      case 'rose':
        iconColor = kPinkAccent;
        break;
      case 'red':
      default:
        iconColor = kRedAccent;
    }
    return Slidable(
      key: ValueKey(wine.id ?? wine.name),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          Expanded(
            child: Center(
              child: IconButton(
                onPressed: () {
                  final shareText = '${wine.name} (${wine.year})\n${wine.winery}, ${wine.region}, ${wine.country}\n${wine.kind} ${wine.type}';
                  Share.share(shareText);
                },
                icon: Icon(Icons.ios_share, size: 36, color: Colors.white),
                tooltip: 'Share',
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: IconButton(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF232323),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: const Text('Delete Wine', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: const Text('Are you sure you want to delete this wine?', style: TextStyle(color: Colors.white70)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Cancel', style: TextStyle(color: Colors.white)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('Delete', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && onDelete != null) {
                    onDelete!();
                  }
                },
                icon: Icon(Icons.delete_forever, size: 36, color: Colors.white),
                tooltip: 'Delete',
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: IconButton(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: const Color(0xFF232323),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: const Text('Archive Wine', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      content: const Text('Move this wine to Archive storage?', style: TextStyle(color: Colors.white70)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Cancel', style: TextStyle(color: Colors.white)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('Archive', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    final archivedWine = Wine(
                      id: wine.id,
                      name: wine.name,
                      year: wine.year,
                      price: wine.price,
                      kind: wine.kind,
                      type: wine.type,
                      winery: wine.winery,
                      grape: wine.grape,
                      region: wine.region,
                      country: wine.country,
                      storage: 'Archive',
                      amount: wine.amount,
                      comment: wine.comment,
                      imageFront: wine.imageFront,
                      imageBack: wine.imageBack,
                      shop: wine.shop,
                      qualification: wine.qualification,
                      size: wine.size,
                      shelfLifeStart: wine.shelfLifeStart,
                      shelfLifeEnd: wine.shelfLifeEnd,
                    );
                    await WineRepository.updateWine(archivedWine);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Wine archived.')),
                    );
                    if (onArchive != null) onArchive!();
                  }
                },
                icon: Icon(Icons.archive, size: 36, color: Colors.white),
                tooltip: 'Archive',
              ),
            ),
          ),
        ],
      ),
      child: Card(
        elevation: AppColors.isDark(context) ? 2 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: AppColors.card(context),
        shadowColor: AppColors.isDark(context) ? Colors.black26 : Colors.grey.withOpacity(0.08),
        child: SizedBox(
          height: 90,
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: onTap ?? () {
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
                        child: Icon(Icons.wine_bar, size: 40, color: iconColor),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 160,
                            child: Text(
                              wine.name,
                              style: TextStyle(
                                color: AppColors.isDark(context) ? Colors.white : Color(0xFF212121),
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (wine.year != null && wine.year != 0)
                            Text(
                              '${wine.year}',
                              style: TextStyle(
                                color: AppColors.isDark(context) ? Colors.white70 : Color(0xFF424242),
                                fontSize: 15,
                              ),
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
                    icon: Icon(Icons.remove, color: AppColors.isDark(context) ? Colors.white : Color(0xFF212121)),
                    tooltip: 'Decrease amount',
                    onPressed: wine.amount == 0 ? null : onDecrement,
                  ),
                  Text(
                    '${wine.amount}',
                    style: TextStyle(
                      color: AppColors.isDark(context) ? Colors.white : Color(0xFF212121),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.add, color: AppColors.isDark(context) ? Colors.white : Color(0xFF212121)),
                    tooltip: 'Increase amount',
                    onPressed: onIncrement,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
