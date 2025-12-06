import 'package:flutter/material.dart';

import 'package:joostwineappv3/core/constants/color_constants.dart';
import 'dart:io';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:go_router/go_router.dart';

class FullScreenImagePage extends StatefulWidget {
  final List<String> imagePaths;
  final int initialIndex;
  const FullScreenImagePage({super.key, required this.imagePaths, this.initialIndex = 0});

  @override
  State<FullScreenImagePage> createState() => _FullScreenImagePageState();
}

class _FullScreenImagePageState extends State<FullScreenImagePage> {

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }
  late int _currentIndex;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width * 0.9;
    final double height = MediaQuery.of(context).size.height * 0.7;
    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: Stack(
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.imagePaths.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final imagePath = widget.imagePaths[index];
                  if (imagePath.startsWith('http')) {
                      return Image.network(
                        imagePath,
                        width: width,
                        height: height,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: width,
                          height: height,
                          color: AppColors.card(context),
                          child: Icon(Icons.broken_image, color: AppColors.white(context)),
                        ),
                      );
                  } else {
                    return Image.file(
                      File(imagePath),
                      width: width,
                      height: height,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: width,
                        height: height,
                        color: AppColors.card(context),
                        child: Icon(Icons.broken_image, color: AppColors.white(context)),
                      ),
                    );
                  }
                },
              ),
            ),
          ),
          if (widget.imagePaths.length > 1)
            Positioned(
              bottom: 64,
              left: 0,
              right: 0,
              child: Center(
                child: SmoothPageIndicator(
                  controller: _pageController,
                  count: widget.imagePaths.length,
                  effect: WormEffect(
                    dotHeight: 14,
                    dotWidth: 14,
                    activeDotColor: AppColors.white(context),
                    dotColor: AppColors.white(context).withOpacity(0.4),
                    paintStyle: PaintingStyle.fill,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 96,
            left: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: AppColors.white(context), size: 32),
                onPressed: () async {
                  try {
                    context.pop();
                  } catch (e) {
                    _showError('Failed to go back.');
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
