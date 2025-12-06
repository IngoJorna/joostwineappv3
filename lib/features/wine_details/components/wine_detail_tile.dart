import 'package:flutter/material.dart';
import 'package:joostwineappv3/core/constants/color_constants.dart';

class WineDetailTile extends StatelessWidget {
  final String label;
  final String value;
  final bool large;
  const WineDetailTile({Key? key, required this.label, required this.value, this.large = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String displayValue = value;
    if ((label == 'Type' || label == 'Storage') && (value.isEmpty || value == '-' || value == 'Standard')) {
      displayValue = 'Standard';
    } else if (value.isEmpty) {
      displayValue = '-';
    }
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        vertical: large ? 22 : 14,
        horizontal: large ? 20 : 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: AppColors.white70(context), fontSize: large ? 17 : 13, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Text(
            displayValue,
            style: TextStyle(
              color: AppColors.white(context),
              fontSize: large ? 22 : 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}
