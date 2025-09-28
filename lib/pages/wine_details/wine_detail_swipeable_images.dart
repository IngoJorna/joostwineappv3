import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';

class WineDetailSwipeableImages extends StatelessWidget {
  final List<String> imagePaths;
  final int currentPage;
  final PageController pageController;
  final Function(int) onPageChanged;
  final Widget Function(BuildContext, String, int) imageBuilder;
  const WineDetailSwipeableImages({
    Key? key,
    required this.imagePaths,
    required this.currentPage,
    required this.pageController,
    required this.onPageChanged,
    required this.imageBuilder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: PageView.builder(
              controller: pageController,
              itemCount: imagePaths.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, index) => imageBuilder(context, imagePaths[index], index),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(imagePaths.length, (i) => Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == currentPage ? AppColors.white(context) : AppColors.white(context).withOpacity(0.4),
                border: Border.all(color: AppColors.white54(context), width: 1),
              ),
            )),
          ),
        ],
      ),
    );
  }
}
