import 'components/wine_detail_header.dart';
import 'components/wine_detail_main_info.dart';
import 'components/wine_detail_tile.dart';
import 'components/wine_detail_image.dart';
import 'components/wine_detail_swipeable_images.dart';
import 'package:flutter/material.dart';
import 'package:joostwineappv3/data/models/wines.dart';

import 'package:joostwineappv3/core/constants/color_constants.dart';
import 'package:joostwineappv3/features/add_wine/add_wine_page.dart';
import 'package:joostwineappv3/features/image_fullscreen/full_screen_image_page.dart';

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
                WineDetailHeader(
                  onBack: () => Navigator.of(context).pop(),
                  onEdit: () => _editWine(context),
                ),
                const SizedBox(height: 32),
                WineDetailMainInfo(
                  name: wine.name,
                  year: wine.year,
                  kind: wine.kind,
                  imageFront: wine.imageFront,
                  imageBack: wine.imageBack,
                  swipeableImages: ((wine.imageFront != null && wine.imageFront!.isNotEmpty) || (wine.imageBack != null && wine.imageBack!.isNotEmpty))
                    ? WineDetailSwipeableImages(
                        imagePaths: [
                          if (wine.imageFront != null && wine.imageFront!.isNotEmpty) wine.imageFront!,
                          if (wine.imageBack != null && wine.imageBack!.isNotEmpty) wine.imageBack!,
                        ],
                        currentPage: _currentPage,
                        pageController: _pageController,
                        onPageChanged: (index) => setState(() => _currentPage = index),
                        imageBuilder: (context, path, index) => GestureDetector(
                          onTap: () async {
                            try {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => FullScreenImagePage(
                                    imagePaths: [
                                      if (wine.imageFront != null && wine.imageFront!.isNotEmpty) wine.imageFront!,
                                      if (wine.imageBack != null && wine.imageBack!.isNotEmpty) wine.imageBack!,
                                    ],
                                    initialIndex: index,
                                  ),
                                ),
                              );
                            } catch (e) {
                              _showError(context, 'Failed to open image.');
                            }
                          },
                          child: WineDetailImage(path: path, large: true),
                        ),
                      )
                    : Center(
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
                ),
                const SizedBox(height: 32),
                WineDetailTile(label: 'Winery', value: wine.winery, large: true),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: WineDetailTile(label: 'Type', value: wine.type, large: true)),
                    const SizedBox(width: 16),
                    Expanded(child: WineDetailTile(label: 'Grape', value: wine.grape, large: true)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: WineDetailTile(label: 'Region', value: wine.region, large: true)),
                    const SizedBox(width: 16),
                    Expanded(child: WineDetailTile(label: 'Country', value: wine.country, large: true)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: WineDetailTile(label: 'Amount', value: wine.amount.toString(), large: true)),
                    const SizedBox(width: 16),
                    Expanded(child: WineDetailTile(label: 'Storage', value: wine.storage, large: true)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: WineDetailTile(label: 'Price', value: '€${wine.price.toStringAsFixed(2)}', large: true)),
                    const SizedBox(width: 16),
                    Expanded(child: WineDetailTile(label: 'Size (L)', value: wine.size != null ? wine.size!.toStringAsFixed(2) : '-', large: true)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: WineDetailTile(label: 'Shop', value: wine.shop ?? '-', large: true)),
                    const SizedBox(width: 16),
                    Expanded(child: WineDetailTile(label: 'Qualification', value: wine.qualification ?? '-', large: true)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: WineDetailTile(label: 'Shelf Life Start', value: wine.shelfLifeStart != null ? wine.shelfLifeStart.toString() : '-', large: true)),
                    const SizedBox(width: 16),
                    Expanded(child: WineDetailTile(label: 'Shelf Life End', value: wine.shelfLifeEnd != null ? wine.shelfLifeEnd.toString() : '-', large: true)),
                  ],
                ),
                const SizedBox(height: 16),
                WineDetailTile(label: 'Comment', value: wine.comment, large: true),
              ],
            ),
          ),
        ),
      ),
    );
  }




}