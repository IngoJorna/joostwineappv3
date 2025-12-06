import 'package:flutter/material.dart';
import 'package:joostwineappv3/core/constants/color_constants.dart';

class WineDetailHeader extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onEdit;
  const WineDetailHeader({Key? key, required this.onBack, required this.onEdit}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.white(context)),
            onPressed: onBack,
          ),
          const SizedBox(width: 8),
          Text(
            'Wine Details',
            style: TextStyle(
              color: AppColors.white(context),
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.edit, color: AppColors.white(context)),
            tooltip: 'Edit Wine',
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}
