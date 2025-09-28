import 'package:flutter/material.dart';

import '../../data/db/wine_database.dart';
import '../wine_detail_page.dart';
import '../../core/constants/color_constants.dart'; // <-- Add this import for color constants


class WineCard extends StatelessWidget {
  final Wine wine;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback? onTap;

  const WineCard({
    super.key,
    required this.wine,
    required this.onDecrement,
    required this.onIncrement,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color iconColor;
    switch (wine.kind.toLowerCase()) {
      case 'white':
        iconColor = AppColors.isDark(context) ? Colors.white : Color(0xFFE0E0E0); // light gray for white wine in light mode
        break;
      case 'rose':
        iconColor = kPinkAccent;
        break;
      case 'red':
      default:
        iconColor = kRedAccent;
    }
    return Card(
      elevation: AppColors.isDark(context) ? 2 : 1, // softer shadow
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
    );
  }
}
