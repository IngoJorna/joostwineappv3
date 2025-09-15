import 'package:flutter/material.dart';

import '../core/constants/color_constants.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';


class OnboardingScreen extends StatefulWidget {
  final VoidCallback? onComplete;
  const OnboardingScreen({Key? key, this.onComplete}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      icons: [Icons.list_alt, Icons.view_list],
      title: 'View Your Wine List',
      description: 'Browse all your wines in one convenient list.',
    ),
    _OnboardingSlide(
      icons: [Icons.add_circle_outline, Icons.camera_alt],
      title: 'Add New Wines',
      description: 'Easily add new bottles to your collection, even with a photo.',
    ),
    _OnboardingSlide(
      icons: [Icons.wine_bar, Icons.info_outline],
      title: 'View Wine Details',
      description: 'See detailed information and tasting notes for each wine.',
    ),
    _OnboardingSlide(
      icons: [Icons.filter_list, Icons.search],
      title: 'Filter & Find',
      description: 'Quickly filter and search wines to find what you want.',
    ),
    _OnboardingSlide(
      icons: [Icons.favorite, Icons.star],
      title: 'Rate & Favorite',
      description: 'Mark your favorite bottles and rate your wines.',
    ),
    _OnboardingSlide(
      icons: [Icons.cloud_upload, Icons.backup],
      title: 'Backup & Sync',
      description: 'Keep your wine list safe with backup and sync options.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: slide.icons.map((icon) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Icon(
                              icon,
                              size: 54,
                              color: AppColors.white(context).withOpacity(0.85),
                            ),
                          )).toList(),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          slide.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppColors.white(context),
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          slide.description,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.white70(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SmoothPageIndicator(
              controller: _controller,
              count: _slides.length,
              effect: WormEffect(
                dotHeight: 10,
                dotWidth: 10,
                activeDotColor: AppColors.white(context),
                dotColor: AppColors.white54(context),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.card(context),
                    foregroundColor: AppColors.white(context),
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _currentPage == _slides.length - 1
                      ? () {
                          if (widget.onComplete != null) {
                            widget.onComplete!();
                          }
                        }
                      : () {
                          _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                        },
                  child: Text(_currentPage == _slides.length - 1 ? 'Get Started' : 'Next'),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  final List<IconData> icons;
  final String title;
  final String description;

  const _OnboardingSlide({
    required this.icons,
    required this.title,
    required this.description,
  });
}
