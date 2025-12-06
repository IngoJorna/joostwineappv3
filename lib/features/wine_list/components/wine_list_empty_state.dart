import 'package:flutter/material.dart';
import 'package:joostwineappv3/core/constants/color_constants.dart';

class WineListEmptyState extends StatelessWidget {
  const WineListEmptyState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Text(
          'Press on the Add Wine button on the bottom right to add your first wine to your list!',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.white70(context),
          ),
        ),
      ),
    );
  }
}
