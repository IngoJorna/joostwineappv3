import 'package:flutter/material.dart';

import '../db/wine_database.dart';
import 'wine_detail_page.dart';
import '../constants.dart'; // <-- Add this import for color constants


class WineCard extends StatelessWidget {
  final Wine wine;
  final Color iconColor;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const WineCard({
    super.key,
    required this.wine,
    required this.iconColor,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      color: AppColors.card(context),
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
                      child: Icon(Icons.wine_bar, size: 40, color: iconColor),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 160, // Adjust as needed for your layout
                          child: Text(
                            wine.name,
                            style: TextStyle(color: AppColors.white(context), fontWeight: FontWeight.bold, fontSize: 18),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${wine.year}',
                          style: TextStyle(color: AppColors.white70(context), fontSize: 15),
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
                  icon: Icon(Icons.remove, color: AppColors.white(context)),
                  tooltip: 'Decrease amount',
                  onPressed: wine.amount == 0 ? null : onDecrement,
                ),
                Text(
                  '${wine.amount}',
                  style: TextStyle(color: AppColors.white(context), fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: Icon(Icons.add, color: AppColors.white(context)),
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
