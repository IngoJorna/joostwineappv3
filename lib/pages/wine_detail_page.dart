import 'package:flutter/material.dart';
import 'dart:io';
import '../data/db/wine_database.dart';

import '../core/constants/color_constants.dart';
import 'add_wine_page.dart';
import 'full_screen_image_page.dart';

class WineDetailPage extends StatefulWidget {
  final Wine wine;
  const WineDetailPage({super.key, required this.wine});

  @override
  State<WineDetailPage> createState() => _WineDetailPageState();
}

class _WineDetailPageState extends State<WineDetailPage> {
  late Wine wine;
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    wine = widget.wine;
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _editWine(BuildContext context) async {
    try {
      final result = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => AddWinePage(
            onWineAdded: () {},
            wineToEdit: wine,
          ),
        ),
      );
      if (result != null && result is Wine) {
        setState(() {
          wine = result;
        });
      }
    } catch (e) {
      _showError(context, 'Failed to open edit page.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top block: Header
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: AppColors.white(context)),
                        onPressed: () => Navigator.of(context).pop(),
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
                        onPressed: () => _editWine(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // Second block: Wine info
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Wine name
                      Text(
                        wine.name,
                        style: TextStyle(
                          color: AppColors.white(context),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 16),
                      // Swipeable images
                        if ((wine.imageFront != null && wine.imageFront!.isNotEmpty) || (wine.imageBack != null && wine.imageBack!.isNotEmpty))
                          Center(
                            child: SizedBox(
                              height: 260,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  return ConstrainedBox(
                                    constraints: const BoxConstraints(maxHeight: 260),
                                    child: _swipeableImages(context, [
                                      if (wine.imageFront != null && wine.imageFront!.isNotEmpty) wine.imageFront!,
                                      if (wine.imageBack != null && wine.imageBack!.isNotEmpty) wine.imageBack!,
                                    ]),
                                  );
                                },
                              ),
                            ),
                          )
                        else
                          Center(
                            child: SizedBox(
                              height: 48,
                              child: Center(
                                child: Text(
                                  '-',
                                  style: TextStyle(
                                    color: AppColors.white70(context),
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      const SizedBox(height: 16),
                      // Year and kind as a single text line
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          '${wine.year} - ${wine.kind}',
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
                ),
                const SizedBox(height: 32),
                // Two-column blocks for other categories
                Row(
                  children: [
                    Expanded(child: _detailTile('Type', wine.type, large: true)),
                    const SizedBox(width: 16),
                    Expanded(child: _detailTile('Winery', wine.winery, large: true)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _detailTile('Grape', wine.grape, large: true)),
                    const SizedBox(width: 16),
                    Expanded(child: _detailTile('Region', wine.region, large: true)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _detailTile('Country', wine.country, large: true)),
                    const SizedBox(width: 16),
                    Expanded(child: _detailTile('Storage', wine.storage, large: true)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _detailTile('Amount', wine.amount.toString(), large: true)),
                    const SizedBox(width: 16),
                    Expanded(child: _detailTile('Price', '€${wine.price.toStringAsFixed(2)}', large: true)),
                  ],
                ),
                const SizedBox(height: 16),
                // Comment full-width block
                _detailTile('Comment', wine.comment, large: true),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _swipeableImages(BuildContext context, List<String> imagePaths) {
    return SizedBox(
      height: 240,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: imagePaths.length,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (context, index) {
                final path = imagePaths[index];
                return GestureDetector(
                  onTap: () async {
                    try {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => FullScreenImagePage(
                            imagePaths: imagePaths,
                            initialIndex: index,
                          ),
                        ),
                      );
                    } catch (e) {
                      _showError(context, 'Failed to open image.');
                    }
                  },
                  child: _wineImage(context, path, large: true),
                );
              },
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
                color: i == _currentPage ? AppColors.white(context) : AppColors.white(context).withOpacity(0.4),
                border: Border.all(color: AppColors.white54(context), width: 1),
              ),
            )),
          ),
        ],
      ),
    );
  }

  Widget _detailTile(String label, String value, {bool large = false}) {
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

  Widget _wineImage(BuildContext context, String path, {bool large = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: large ? 16 : 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(large ? 24 : 16),
        child: _buildImage(context, path, large: large),
      ),
    );
  }

  Widget _buildImage(BuildContext context, String path, {bool fullScreen = false, bool large = false}) {
    final size = MediaQuery.of(context).size;
    final double width = fullScreen
        ? size.width * 0.9
        : (large ? 180 : 120);
    final double height = fullScreen
        ? size.height * 0.7
        : (large ? 240 : 160);
    if (path.startsWith('http')) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: width,
          height: height,
          color: AppColors.card(context),
          child: Icon(Icons.broken_image, color: AppColors.white(context), size: 40),
        ),
      );
    } else {
      return Image.file(
        File(path),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: width,
          height: height,
          color: AppColors.card(context),
          child: Icon(Icons.broken_image, color: AppColors.white(context), size: 40),
        ),
      );
    }
  }
}