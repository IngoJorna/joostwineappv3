import 'package:flutter/material.dart';
import 'package:joostwineappv3/core/constants/color_constants.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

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
          SmoothPageIndicator(
            controller: pageController,
            count: imagePaths.length,
            effect: WormEffect(
              dotHeight: 10,
              dotWidth: 10,
              activeDotColor: AppColors.white(context),
              dotColor: AppColors.white(context).withOpacity(0.4),
              paintStyle: PaintingStyle.fill,
            ),
          ),
        ],
      ),
    );
  }
}
