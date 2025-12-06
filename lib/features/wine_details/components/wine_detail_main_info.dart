import 'package:flutter/material.dart';
import 'package:joostwineappv3/core/constants/color_constants.dart';

class WineDetailMainInfo extends StatelessWidget {
  final String name;
  final int? year;
  final String kind;
  final String? imageFront;
  final String? imageBack;
  final Widget swipeableImages;
  const WineDetailMainInfo({
    Key? key,
    required this.name,
  this.year,
    required this.kind,
    required this.imageFront,
    required this.imageBack,
    required this.swipeableImages,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            name,
            style: TextStyle(
              color: AppColors.white(context),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          swipeableImages,
          const SizedBox(height: 16),
          const SizedBox(height: 8),
          if (year != null && year != 0)
            Center(
              child: Text(
                '$year - $kind',
                style: TextStyle(
                  color: AppColors.white70(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            Center(
              child: Text(
                '$kind',
                style: TextStyle(
                  color: AppColors.white70(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}
